import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/utils/battery_optimizer.dart';
import 'package:general/src/features/home/domain/entities/room_entity.dart';
import 'package:general/src/features/room/presentation/room_controller.dart';
import 'package:general/src/features/room_live/compnents/effect/zego_effects_service.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/rtm_video_handler.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:zego_effects_plugin/zego_effects_plugin.dart';
import 'package:zego_express_engine/zego_express_engine.dart';

class ZegoController {
  static String appSign = "";
  static String liveType = "";
  static int appID = 0;
  static ValueNotifier<Widget> localView = ValueNotifier<Widget>(Container());
  static ValueNotifier<List<Map<int, Widget>>> remoteViews =
      ValueNotifier<List<Map<int, Widget>>>([]);
  static int? localViewID;
  static Map<int, int> remoteViewIDs = {};

  Future<void> createEngine() async {
    WakelockPlus.enable();
    if (ConstantsManager.hasFilter) {
      EffectsService().init(appID, appSign);
    }
    WidgetsFlutterBinding.ensureInitialized();
    await [Permission.microphone, Permission.camera].request();

    await ZegoExpressEngine.createEngineWithProfile(ZegoEngineProfile(
      appID,
      ZegoScenario.Broadcast,
      appSign: appSign,
      enablePlatformView: false,
    )).catchError((error) {
      Methods.showToast(
        navKey.currentState!.context,
        message: "Error creating Zego engine please try again",
        isError: true,
      );
      Navigator.pop(navKey.currentState!.context);
      log('Error creating Zego engine: $error');
    });

    BatteryOptimizer().initialize();

    if (ConstantsManager.hasFilter) {
      // Enable custom video preprocessing for ExpressEngine
      ZegoCustomVideoProcessConfig config =
          ZegoCustomVideoProcessConfig(ZegoVideoBufferType.GLTexture2D);
      config.bufferType = ZegoVideoBufferType.GLTexture2D;

      // Enable custom video pre-processing
      ZegoExpressEngine.instance.enableCustomVideoProcessing(true, config);
    }

    final user = ZegoUser(
      "${MyDataModel.getInstance().id}",
      MyDataModel.getInstance().name ?? '',
    );

    final roomID = RoomData.instance.room.id!.toString();

    ZegoRoomConfig roomConfig = ZegoRoomConfig.defaultConfig()
      ..isUserStatusNotify = true;

    await ZegoExpressEngine.instance
        .loginRoom(roomID, user, config: roomConfig)
        .then((ZegoRoomLoginResult loginRoomResult) async {
      // log('error_code:${loginRoomResult.errorCode}, extended_data:${loginRoomResult.extendedData}');
      if (loginRoomResult.errorCode == 0) {
        ZegoExpressEngine.instance.setAudioRouteToSpeaker(true);
        MainController().onJoinRoom();
      } else {
        // log('failed: ${loginRoomResult.errorCode}');
      }
    });
  }

  void stopListenEvent() {
    ZegoExpressEngine.onRoomUserUpdate = null;
    ZegoExpressEngine.onRoomStreamUpdate = null;
    ZegoExpressEngine.onRoomStateUpdate = null;
    ZegoExpressEngine.onPublisherStateUpdate = null;
  }

  Future<void> logoutRoom({
    required String roomId,
  }) async {
    if (ConstantsManager.hasFilter) {
      ZegoEffectsPlugin.instance.destroy();
      ZegoEffectsPlugin.instance.enableImageProcessing(false);
    }
    stopPublish();
    stopPreview();
    await ZegoExpressEngine.instance.logoutRoom(roomId);
  }

  Future<void> startPreview() async {
    await ZegoExpressEngine.instance.createCanvasView((viewID) {
      localViewID = viewID;
      ZegoCanvas previewCanvas =
          ZegoCanvas(viewID, viewMode: ZegoViewMode.AspectFill);
      ZegoExpressEngine.instance.startPreview(canvas: previewCanvas);
    }).then((canvasViewWidget) {
      localView.value = canvasViewWidget!;
    });
  }

  Future<void> stopPreview() async {
    ZegoExpressEngine.instance.stopPreview();
    if (localViewID != null) {
      await ZegoExpressEngine.instance.destroyCanvasView(localViewID!);
      localViewID = null;
      localView.value = Container();
    }
  }

  Future<void> startPublish() async {
    String streamID =
        '${RoomData.instance.room.id!.toString()}_${MyDataModel.getInstance().id}_call';
    ZegoExpressEngine.instance.enableCamera(MainController.isHost);

    ZegoExpressEngine.instance.muteMicrophone(!MainController.isHost);

    ZegoExpressEngine.instance.useFrontCamera(true);
    ZegoExpressEngine.instance.setVideoMirrorMode(
      ZegoVideoMirrorMode.BothMirror,
    );

    return ZegoExpressEngine.instance.startPublishingStream(streamID);
  }

  Future<void> stopPublish() async {
    return ZegoExpressEngine.instance.stopPublishingStream();
  }

  void startListenEvent(BuildContext context) {
    ZegoExpressEngine.onIMRecvCustomCommand = (roomId, userId, message) {
      Map<String, dynamic> result = jsonDecode(message);
      // log("RTM =====> $result");
      rtmVideoHandler(
        result: result,
        userID: MyDataModel.getInstance().id!,
        context: context,
      );
    };
    ZegoExpressEngine.onRoomUserUpdate = (
      roomID,
      updateType,
      List<ZegoUser> userList,
    ) {
      // log("Remote user ${userList.map((user) => user.userID).join(", ")} ${updateType.name}");

      for (final user in userList) {
        final int userId = int.tryParse(user.userID) ?? 0;
        if (userId == 0) continue;

        if (updateType.name == "Add") {
          MainController().onRemoteUserJoined(
            name: MyDataModel.getInstance().name ?? "",
            userId: MyDataModel.getInstance().id ?? 0,
            userImage: MyDataModel.getInstance().profile?.image ?? "",
            remoteUid: userId,
          );
        } else {
          if (MainController.invitedUsers.value.contains(userId)) {
            MainController.invitedUsers.value.remove(userId);
            MainController.invitedUsers.notifyListeners();
            ZegoController().setVideoConfig();
          }
          if (MainController.mutedAudioUsers.value.contains(userId)) {
            MainController.mutedAudioUsers.value.remove(userId);
            MainController.mutedAudioUsers.notifyListeners();
          }
          if (MainController.waitingInvitationUsers.value.contains(userId)) {
            MainController.waitingInvitationUsers.value.remove(userId);
            MainController.waitingInvitationUsers.notifyListeners();
          }
          if (MainController.mutedVideoUsers.value.contains(userId)) {
            MainController.mutedVideoUsers.value.remove(userId);
            MainController.mutedVideoUsers.notifyListeners();
          }

          if (userId == RoomData.instance.room.ownerId) {
            MainController().exitChannel(
              context: context,
              userId: MyDataModel.getInstance().id ?? 0,
              roomId: roomID,
            );

            if (LayoutPage.isKeepInRoom.value) {
              LayoutPage.isKeepInRoom.value = false;
            } else {
              if (navigatorObserver.currentRoute != Routes.endedLiveScreen) {
                Navigator.pushReplacementNamed(
                  context,
                  Routes.endedLiveScreen,
                  arguments: RoomEntity(
                    name: RoomData.instance.room.ownerName,
                    cover: RoomData.instance.room.roomCover,
                    roomBackground: RoomData.instance.room.roomCover,
                  ),
                );
              }
            }
          }

          MainController.usersInRoom.value.remove(userId);
          MainController.usersInRoom.notifyListeners();
        }
      }
    };
    ZegoExpressEngine.onRoomStreamUpdate =
        (roomID, updateType, List<ZegoStream> streamList, extendedData) {
      for (int i = 0; i < streamList.length; i++) {
        // log("Stream List ${streamList[i].streamID} ====> $updateType");
      }
      // log("Remote stream state update: ${streamList.toList().toString()}  ====> $updateType");
      if (updateType == ZegoUpdateType.Add) {
        for (final stream in streamList) {
          startPlayStream(stream.streamID);
        }
      } else {
        for (final stream in streamList) {
          stopPlayStream(stream.streamID);
        }
      }
    };
    ZegoExpressEngine.onRemoteMicStateUpdate = (remoteUserId, status) {
      // log("Remote audio state update: $remoteUserId  ====> $status");
      int userID = int.parse(remoteUserId.split('_')[1]);
      if (status == ZegoRemoteDeviceState.Mute ||
          status == ZegoRemoteDeviceState.Disable) {
        if (!MainController.mutedAudioUsers.value.contains(userID)) {
          MainController.mutedAudioUsers.value.add(userID);
        }
      } else if (status == ZegoRemoteDeviceState.Open) {
        MainController.mutedAudioUsers.value.remove(userID);
        MainController.callState.value = false;
        MainController.callState.notifyListeners();
      } else if (status == ZegoRemoteDeviceState.InBackground) {
        MainController.callState.value = true;
        MainController.callState.notifyListeners();
      }
      // log('MainController.muted-users audio ${MainController.mutedAudioUsers.value}');
      MainController.mutedAudioUsers.notifyListeners();
    };

    // Handle remote camera state changes
    ZegoExpressEngine.onRemoteCameraStateUpdate = (remoteUserId, status) {
      // log("Remote camera state update: $remoteUserId ====> $status");
      int userID = int.parse(remoteUserId.split('_')[1]);

      // Update the camera state for the specific user
      if (status == ZegoRemoteDeviceState.Mute ||
          status == ZegoRemoteDeviceState.Disable) {
        if (!MainController.mutedVideoUsers.value.contains(userID)) {
          MainController.mutedVideoUsers.value.add(userID);
        }
      } else if (status == ZegoRemoteDeviceState.Open) {
        MainController.mutedVideoUsers.value.remove(userID);
        MainController.callState.value = false;
        MainController.callState.notifyListeners();
      } else if (status == ZegoRemoteDeviceState.InBackground) {
        MainController.callState.value = true;
        MainController.callState.notifyListeners();
      }
      log('MainController.muted-users video ${MainController.mutedVideoUsers.value}');
      MainController.mutedVideoUsers.notifyListeners();
    };

    ZegoExpressEngine.onPlayerRenderCameraVideoFirstFrame = (streamId) {
      log('Render Camera Frame $streamId');
      MainController.isEngineInitialized.value = true;
    };
  }

  void takeOffSeat(int userId) {
    if (MainController.mutedAudioUsers.value.contains(userId)) {
      MainController.mutedAudioUsers.value.remove(userId);
    }
    if (MainController.mutedVideoUsers.value.contains(userId)) {
      MainController.mutedVideoUsers.value.remove(userId);
    }
    ZegoController().stopPreview();
    ZegoController().stopPublish();
    ZegoExpressEngine.instance.muteMicrophone(true);
    ZegoExpressEngine.instance.enableCamera(false);
  }

// Update the startPlayStream method
  Future<void> startPlayStream(String streamID) async {
    int userID = int.parse(streamID.split('_')[1]);
    await ZegoExpressEngine.instance.createCanvasView((viewID) {
      remoteViewIDs[userID] = viewID;
      if (MainController.isHost) {
        ZegoCanvas canvas = ZegoCanvas(
          viewID,
          viewMode: ZegoViewMode.AspectFill,
        );

        ZegoExpressEngine.instance.startPlayingStream(
          streamID,
          canvas: canvas,
          config: ZegoPlayerConfig.defaultConfig(),
        );
      } else {
        ZegoCanvas canvas = ZegoCanvas(
          viewID,
          viewMode: ZegoViewMode.AspectFill,
        );
        var playerConfig = ZegoPlayerConfig.defaultConfig();
        if (ZegoController.liveType == "L3") {
          playerConfig.resourceMode = ZegoStreamResourceMode.OnlyL3;
        } else if (ZegoController.liveType == "CDN") {
          playerConfig.resourceMode = ZegoStreamResourceMode.OnlyCDN;
        } else {
          playerConfig.resourceMode = ZegoStreamResourceMode.OnlyRTC;
        }
        ZegoExpressEngine.instance.startPlayingStream(
          streamID,
          canvas: canvas,
          config: playerConfig,
        );
      }
    }).then((canvasViewWidget) {
      if (canvasViewWidget != null) {
        remoteViews.value.add({userID: canvasViewWidget});
        remoteViews.notifyListeners();
      }
    });
  }

// Update the stopPlayStream method
  Future<void> stopPlayStream(String streamID) async {
    ZegoExpressEngine.instance.stopPlayingStream(streamID);
    int userID = int.parse(streamID.split('_')[1]);

    // Remove the corresponding viewID from the map
    if (remoteViewIDs.containsKey(userID)) {
      int viewIDToRemove = remoteViewIDs[userID]!;
      ZegoExpressEngine.instance.destroyCanvasView(viewIDToRemove);
      remoteViewIDs.remove(userID);
    }

    // Remove the user from remoteViews
    remoteViews.value.removeWhere((map) => map.containsKey(userID));
    remoteViews.notifyListeners();
  }

  void setVideoConfig() async {
    final bool isGuest = MainController.invitedUsers.value
        .contains(MyDataModel.getInstance().id);

    if (MainController.isHost || isGuest) {
      if (MainController.invitedUsers.value.length == 1 ||
          MainController.invitedUsers.value.isEmpty) {
        ZegoVideoConfig config =
            ZegoVideoConfig.preset(ZegoVideoConfigPreset.Preset720P);
        await ZegoExpressEngine.instance.setVideoConfig(config);
      } else if (MainController.invitedUsers.value.length == 2) {
        ZegoVideoConfig config =
            ZegoVideoConfig.preset(ZegoVideoConfigPreset.Preset360P);
        await ZegoExpressEngine.instance.setVideoConfig(config);
      }
    }
  }

  void goLive(int userId) {
    ZegoController().startPreview();
    ZegoController().startPublish();
    ZegoExpressEngine.instance
        .enableCamera(!MainController.mutedVideoUsers.value.contains(userId));
    ZegoExpressEngine.instance
        .muteMicrophone(MainController.mutedAudioUsers.value.contains(userId));
  }

  Future<void> sendRTM({
    required Map<String, dynamic> map,
  }) async {
    String jsonString = jsonEncode(map);

    await ZegoExpressEngine.instance.sendCustomCommand(
      (RoomData.instance.room.id ?? -1).toString(),
      jsonString,
      [],
    );
  }
}
