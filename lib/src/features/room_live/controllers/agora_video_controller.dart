// import 'dart:convert';
// import 'dart:developer';
// import 'package:general/src/core/index.dart';
// import 'package:general/src/features/home/domain/entities/room_entity.dart';
// import 'package:agora_rtc_engine/agora_rtc_engine.dart';
// import 'package:agora_rtm/agora_rtm.dart';
// import 'package:general/src/features/room/presentation/room_controller.dart';
// import 'package:general/src/features/room_live/controllers/main_controller.dart';
// import 'package:general/src/features/room_live/controllers/rtm_video_handler.dart';
// import 'package:permission_handler/permission_handler.dart';

// class AgoraVideoController {
//   static late RtcEngine engine;
//   static late RtmClient rtmClient;
//   static String userToken = '';
//   static String rtmToken = '';
//   static String appId = '';

//   Future<void> initAgora(BuildContext context) async {
//     AgoraVideoController.engine = createAgoraRtcEngine();
//     await initRTM(context);
//     if (MainController.isHost) {
//       await [Permission.microphone, Permission.camera, Permission.phone]
//           .request();
//     } else {
//       await [Permission.microphone, Permission.camera].request();
//     }
//     await AgoraVideoController.engine.initialize(RtcEngineContext(
//       appId: AgoraVideoController.appId,
//       channelProfile: ChannelProfileType.channelProfileCommunication,
//     ));

//     await AgoraVideoController.engine.joinChannel(
//       token: AgoraVideoController.userToken,
//       channelId: RoomData.instance.room.id.toString(),
//       options: const ChannelMediaOptions(
//         autoSubscribeVideo: true,
//         autoSubscribeAudio: true,
//         publishCameraTrack: true,
//         publishMicrophoneTrack: true,
//         clientRoleType: ClientRoleType.clientRoleBroadcaster,
//       ),
//       uid: MyDataModel.getInstance().id!,
//     );

//     await AgoraVideoController.engine.enableVideo();

//     AgoraVideoController.engine.registerEventHandler(
//       RtcEngineEventHandler(
//         onJoinChannelSuccess: (RtcConnection connection, int elapsed) async {
//           log("Local user ${connection.localUid} joined");
//           MainController().onJoinRoom();
//         },
//         onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
//           log("Remote user $remoteUid joined");

//           MainController().onRemoteUserJoined(
//             name: MyDataModel.getInstance().name ?? "",
//             userId: MyDataModel.getInstance().id!,
//             userImage: MyDataModel.getInstance().profile?.image ?? "",
//             remoteUid: remoteUid,
//           );
//         },
//         onUserOffline: (RtcConnection connection, int remoteUid,
//             UserOfflineReasonType reason) {
//           log("Remote user $remoteUid left");
//           int? currentSeatIndex = MainController.usersOnSeat.value.entries
//               .firstWhere(
//                 (entry) => entry.value['id'] == remoteUid,
//                 orElse: () => const MapEntry(-1, {}),
//               )
//               .key;
//           if (currentSeatIndex != -1) {
//             MainController.usersOnSeat.value.remove(currentSeatIndex);
//             MainController.usersOnSeat.notifyListeners();
//           }
//           if (MainController.waitingInvitationUsers.value.contains(remoteUid)) {
//             MainController.waitingInvitationUsers.value.remove(remoteUid);
//             MainController.waitingInvitationUsers.notifyListeners();
//           }
//           if (MainController.invitedUsers.value.contains(remoteUid)) {
//             MainController.invitedUsers.value.remove(remoteUid);
//             MainController.invitedUsers.notifyListeners();
//           }

//           if (MainController.mutedAudioUsers.value.contains(remoteUid)) {
//             MainController.mutedAudioUsers.value.remove(remoteUid);
//             MainController.mutedAudioUsers.notifyListeners();
//           }

//           if (MainController.mutedVideoUsers.value.contains(remoteUid)) {
//             MainController.mutedVideoUsers.value.remove(remoteUid);
//             MainController.mutedVideoUsers.notifyListeners();
//           }
//           MainController.usersInRoom.value.remove(remoteUid);
//           MainController.usersInRoom.notifyListeners();
//           if (remoteUid == RoomData.instance.room.ownerId) {
//             MainController().exitChannel(
//                 context: context, userId: MyDataModel.getInstance().id ?? 0);

//             Navigator.pushReplacementNamed(
//               context,
//               Routes.endedLiveScreen,
//               arguments: RoomEntity(
//                 roomName: RoomData.instance.room.roomName,
//                 cover: RoomData.instance.room.roomCover,
//                 roomBackground: RoomData.instance.room.roomBackground,
//               ),
//             );
//           }
//         },
//         onRemoteAudioStateChanged:
//             (connection, remoteUid, state, reason, elapsed) {
//           log("$remoteUid  ====> $state");
//           if (state == RemoteAudioState.remoteAudioStateStopped) {
//             if (!MainController.mutedAudioUsers.value.contains(remoteUid)) {
//               MainController.mutedAudioUsers.value.add(remoteUid);
//             }
//           } else if (state == RemoteAudioState.remoteAudioStateStarting) {
//             MainController.mutedAudioUsers.value.remove(remoteUid);
//             MainController.callState.value = false;
//             MainController.callState.notifyListeners();
//           } else if (state == RemoteAudioState.remoteAudioStateFrozen) {
//             MainController.callState.value = true;
//             MainController.callState.notifyListeners();
//           }
//           log('MainController.mutedUsers ${MainController.mutedAudioUsers.value}');
//           MainController.mutedAudioUsers.notifyListeners();
//         },
//         onRemoteVideoStateChanged:
//             (connection, remoteUid, state, reason, elapsed) {
//           log("Remote video state changed: $remoteUid ====> $state");

//           if (state == RemoteVideoState.remoteVideoStateStopped) {
//             if (!MainController.mutedVideoUsers.value.contains(remoteUid)) {
//               MainController.mutedVideoUsers.value.add(remoteUid);
//             }
//           } else if (state == RemoteVideoState.remoteVideoStateStarting) {
//             MainController.mutedVideoUsers.value.remove(remoteUid);
//             MainController.callState.value = false;
//             MainController.callState.notifyListeners();
//           } else if (state == RemoteVideoState.remoteVideoStateFrozen) {
//             MainController.callState.value = true;
//             MainController.callState.notifyListeners();
//           }

//           log('MainController.mutedUsers ${MainController.mutedVideoUsers.value}');
//           MainController.mutedVideoUsers.notifyListeners();
//         },
//       ),
//     );
//   }

//   Future<void> initRTM(BuildContext context) async {
//     try {
//       final (status, client) = await RTM(
//         AgoraVideoController.appId,
//         MyDataModel.getInstance().id.toString(),
//       );
//       if (status.error == true) {
//         log('${status.operation} failed due to ${status.reason}, error code: ${status.errorCode}');
//       } else {
//         AgoraVideoController.rtmClient = client;
//         log('Initialize success!');
//       }
//     } catch (e) {
//       log('Initialize failed!:$e');
//     }

//     try {
//       // Login to Signaling
//       var (status, response) = await AgoraVideoController.rtmClient.login(
//         AgoraVideoController.rtmToken,
//       );
//       if (status.error == true) {
//         log('${status.operation} failed due to ${status.reason}, error code: ${status.errorCode}');
//       } else {
//         log('login RTM success!');
//       }
//     } catch (e) {
//       log('Failed to login: $e');
//     }

//     try {
//       // Subscribe to a channel
//       var (status, response) = await AgoraVideoController.rtmClient
//           .subscribe(RoomData.instance.room.id.toString());
//       if (status.error == true) {
//         log('${status.operation} failed due to ${status.reason}, error code: ${status.errorCode}');
//       } else {
//         log('subscribe channel: ${RoomData.instance.room.id.toString()} success!');
//       }
//     } catch (e) {
//       log('Failed to subscribe channel: $e');
//     }
//     listenToRTM(context);
//   }

//   void listenToRTM(BuildContext context) {
//     AgoraVideoController.rtmClient.addListener(
//       message: (event) {
//         Map<String, dynamic> result = jsonDecode(utf8.decode(event.message!));

//         log("RTM =====> $result");

//         rtmVideoHandler(
//           result: result,
//           userID: MyDataModel.getInstance().id ?? 0,
//           context: context,
//         );
//       },
//       linkState: (event) {
//         log('link state changed from ${event.previousState} to ${event.currentState}');
//         log('reason: ${event.reason}, due to operation ${event.operation}');
//       },
//     );
//   }

//   Future<void> unInitRTM() async {
//     try {
//       var (status, response) = await AgoraVideoController.rtmClient
//           .unsubscribe(RoomData.instance.room.id.toString());
//       if (status.error == true) {
//         log('${status.operation} failed due to ${status.reason}, error code: ${status.errorCode}');
//       } else {
//         log('unsubscribe success!');
//       }
//     } catch (e) {
//       log('something went wrong with logout: $e');
//     }

//     try {
//       var (status, response) = await AgoraVideoController.rtmClient.logout();
//       if (status.error == true) {
//         log('${status.operation} failed due to ${status.reason}, error code: ${status.errorCode}');
//       } else {
//         log('logout RTM success!');
//       }
//     } catch (e) {
//       log('something went wrong with logout: $e');
//     }
//   }

//   // Remove reInitAgoraForAudioOnly method - not used anywhere

//   Future<void> takeOffSeat() async {
//     await AgoraVideoController.engine.enableLocalVideo(false);
//     await AgoraVideoController.engine.enableLocalAudio(false);
//     await AgoraVideoController.engine.muteLocalAudioStream(true);
//     await AgoraVideoController.engine.muteLocalVideoStream(true);
//     await AgoraVideoController.engine.stopPreview();
//     //await AgoraVideoController.engine.disableVideo();
//     await AgoraVideoController.engine.updateChannelMediaOptions(
//       const ChannelMediaOptions(
//         publishCameraTrack: false,
//         publishMicrophoneTrack: false,
//       ),
//     );
//   }

//   Future<void> takeOnSeat() async {
//     await AgoraVideoController.engine.enableLocalVideo(true);
//     await AgoraVideoController.engine.enableLocalAudio(true);
//     await AgoraVideoController.engine.muteLocalAudioStream(false);
//     await AgoraVideoController.engine.muteLocalVideoStream(false);
//     await AgoraVideoController.engine.startPreview();
//     await AgoraVideoController.engine.enableVideo();
//     await AgoraVideoController.engine.updateChannelMediaOptions(
//       const ChannelMediaOptions(
//         publishCameraTrack: true,
//         publishMicrophoneTrack: true,
//       ),
//     );
//   }

//   void onJoinRoom() async {
//     await AgoraVideoController.engine.setEnableSpeakerphone(true);
//     if (!MainController.isHost) {
//       await AgoraVideoController.engine.enableLocalAudio(false);
//     } else {
//       await AgoraVideoController.engine.enableLocalAudio(true);
//     }
//   }

//   Future<void> leaveChannel() async {
//     takeOffSeat();
//     unInitRTM();
//     MainController.invitedUsers.value.clear();
//     MainController.invitedUsers.value.clear();
//     MainController.isHost = false;
//     await AgoraVideoController.engine.leaveChannel();
//     await AgoraVideoController.engine.release();
//   }

//   void sendRTM({
//     required Map<String, dynamic> map,
//   }) async {
//     String jsonString = jsonEncode(map);

//     var (status, response) = await AgoraVideoController.rtmClient.publish(
//       RoomData.instance.room.id.toString(),
//       jsonString,
//       channelType: RtmChannelType.message,
//     );
//     if (status.error == true) {
//       log('${status.operation} failed, errorCode: ${status.errorCode}, due to ${status.reason}');
//     } else {
//       log('${status.operation} success!');
//     }
//   }

//   void goLive(int userId) {
//     AgoraVideoController().takeOnSeat();
//   }

//   Future<void> endLive(int userId) async {
//     AgoraVideoController().takeOffSeat();
//     MainController.waitingInvitationUsers.value.clear();
//   }
// }
