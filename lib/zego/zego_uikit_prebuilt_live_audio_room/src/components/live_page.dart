// Dart imports:
import 'dart:async';
import 'dart:core';

// Flutter imports:
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/room/presentation/youtube/privacy_dialog.dart';
import 'package:general/src/features/room/presentation/youtube/youtube_search_dialog.dart';
import 'package:general/src/features/room/presentation/youtube/youtube_view.dart';
import 'package:general/src/features/room/room.dart';

// Project imports:
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/audio_video/background.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/audio_video/foreground.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/audio_video/seat_container.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/bottom_bar.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/defines.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/message/view.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/pop_up_manager.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/connect/connect_manager.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/seat/plugins.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/seat/seat_manager.dart';

import '../../../../src/core/index.dart';
import '../../../../src/features/auth/domain/entities/my_data_entity.dart';

/// @nodoc
/// user and sdk should be login and init before page enter
class ZegoLiveAudioRoomPage extends StatefulWidget {
  const ZegoLiveAudioRoomPage({
    super.key,
    this.prebuiltController,
    required this.appID,
    required this.appSign,
    required this.userID,
    required this.userName,
    required this.specialIdImage,
    required this.imageColorEntity,
    required this.liveID,
    required this.config,
    required this.events,
    required this.defaultEndAction,
    required this.defaultLeaveConfirmationAction,
    required this.seatManager,
    required this.connectManager,
    required this.popUpManager,
    this.plugins,
  });

  final int appID;
  final String appSign;

  final String userID;
  final String userName;
  final String? specialIdImage;
  final ImageColorEntity? imageColorEntity;
  final String liveID;

  final ZegoUIKitPrebuiltLiveAudioRoomConfig config;
  final ZegoUIKitPrebuiltLiveAudioRoomEvents events;
  final void Function(ZegoLiveAudioRoomEndEvent event) defaultEndAction;
  final Future<bool> Function(
    ZegoLiveAudioRoomLeaveConfirmationEvent event,
  ) defaultLeaveConfirmationAction;

  final ZegoLiveAudioRoomSeatManager seatManager;
  final ZegoLiveAudioRoomConnectManager connectManager;
  final ZegoLiveAudioRoomPopUpManager popUpManager;
  final ZegoUIKitPrebuiltLiveAudioRoomController? prebuiltController;
  final ZegoLiveAudioRoomPlugins? plugins;

  @override
  State<ZegoLiveAudioRoomPage> createState() => _ZegoLiveAudioRoomPageState();
}

class _ZegoLiveAudioRoomPageState extends State<ZegoLiveAudioRoomPage>
    with SingleTickerProviderStateMixin {
  /// had sort the host be first
  bool audioVideoContainerHostHadSorted = false;

  List<StreamSubscription<dynamic>?> subscriptions = [];

  double get bottomBarHeight =>
      widget.config.bottomMenuBar.visible ? 124.zR : 0;

  @override
  void initState() {
    super.initState();

    subscriptions.add(ZegoUIKit()
        .getTurnOnYourMicrophoneRequestStream()
        .listen(onTurnOnYourMicrophoneRequest));
  }

  @override
  void dispose() {
    super.dispose();

    for (final subscription in subscriptions) {
      subscription?.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: ColorManager.black.withValues(alpha: (0.8)),
        body: PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, dynamic result) async {
            if (didPop) {
              return;
            }

            final endConfirmationEvent =
                ZegoLiveAudioRoomLeaveConfirmationEvent(
              context: context,
            );
            defaultAction() async {
              return widget
                  .defaultLeaveConfirmationAction(endConfirmationEvent);
            }

            final canLeave = await widget.events.onLeaveConfirmation!(
              endConfirmationEvent,
              defaultAction,
            );
            ZegoLoggerService.logInfo(
              'onPopInvoked, canLeave:$canLeave',
              tag: 'audio-room',
              subTag: 'prebuilt',
            );

            if (canLeave) {
              if (context.mounted) {
                Navigator.of(
                  context,
                  rootNavigator: widget.config.rootNavigator,
                ).pop(false);
              } else {
                ZegoLoggerService.logInfo(
                  'onPopInvoked, context not mounted',
                  tag: 'audio-room',
                  subTag: 'prebuilt',
                );
              }
            }
          },
          child: ZegoScreenUtilInit(
            designSize: const Size(750, 1334),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) {
              return clickListener(
                child: LayoutBuilder(builder: (context, constraints) {
                  return Stack(
                    children: [
                      background(context, constraints.maxHeight),
                      audioVideoContainer(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      ),
                      foreground(context, constraints.maxHeight),
                    ],
                  );
                }),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget clickListener({required Widget child}) {
    return GestureDetector(
      onTap: () {
        /// listen only click event in empty space
      },
      child: Listener(
        ///  listen for all click events in current view, include the click
        ///  receivers(such as button...), but only listen
        child: AbsorbPointer(
          absorbing: false,
          child: child,
        ),
      ),
    );
  }

  Widget background(BuildContext context, double height) {
    return Positioned(
      top: 0,
      left: 0,
      child: Container(
        width: 750.zW,
        height: height,
        decoration: const BoxDecoration(
          color: Color(0xffF4F4F6),
        ),
        child: widget.config.background,
      ),
    );
  }

  Widget foreground(BuildContext context, double height) {
    return widget.config.foreground ?? Container();
  }

  Widget audioVideoContainer(double maxWidth, double maxHeight) {
    final seatContainer = ZegoLiveAudioRoomSeatContainer(
      seatManager: widget.seatManager,
      layoutConfig: widget.config.seat.layout,
      foregroundBuilder: (
        BuildContext context,
        Size size,
        ZegoUIKitUser? user,
        Map<String, dynamic> extraInfo,
      ) {
        return ZegoLiveAudioRoomSeatForeground(
          user: user,
          extraInfo: extraInfo,
          size: size,
          seatManager: widget.seatManager,
          connectManager: widget.connectManager,
          popUpManager: widget.popUpManager,
          config: widget.config,
          events: widget.events,
          prebuiltController: widget.prebuiltController,
        );
      },
      backgroundBuilder: (
        BuildContext context,
        Size size,
        ZegoUIKitUser? user,
        Map<String, dynamic> extraInfo,
      ) {
        return ZegoLiveAudioRoomSeatBackground(
          user: user,
          extraInfo: extraInfo,
          size: size,
          seatManager: widget.seatManager,
          config: widget.config,
        );
      },
      sortAudioVideo: audioVideoViewSorter,
      avatarBuilder: widget.config.seat.avatarBuilder,
      showSoundWavesInAudioMode: widget.config.seat.showSoundWaveInAudioMode,
      soundWaveColor: widget.config.seat.soundWaveColor,
    );

    return Stack(
      children: [
        if (RoomData.instance.kLayoutMode == LayoutMode.cinemaMode)
          Container(
            width: MediaQuery.sizeOf(context).width,
            height: ConstantsManager.isTempoApp
                ? MediaQuery.sizeOf(context).height / 1.95
                : MediaQuery.sizeOf(context).height / 1.835,
            decoration: RoomData.instance.kLayoutMode == LayoutMode.cinemaMode
                ? BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(AssetsManager.cinemaBackgroundTop),
                      fit: BoxFit.fill,
                    ),
                  )
                : null,
          ),
        SizedBox(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          child: ValueListenableBuilder(
            valueListenable: PkController.showPK,
            builder: (context, bool isShowPk, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ValueListenableBuilder(
                  valueListenable: OwnerOfRoom.isEditRoom,
                  builder: (context, editValue, _) {
                    return RoomHeader(
                      roomName:
                          RoomData.instance.roomDataUpdates['room_name'] == ''
                              ? RoomData.instance.room.roomName ?? ''
                              : RoomData
                                      .instance.roomDataUpdates['room_name'] ??
                                  '',
                      room: RoomData.instance.room,
                      myDataModel: MyDataModel.getInstance(),
                      introRoom:
                          RoomData.instance.roomDataUpdates['room_intro'] ?? '',
                      roomImg: RoomData.instance.roomDataUpdates['room_img'] ==
                              ''
                          ? RoomData.instance.room.roomCover ?? ""
                          : RoomData.instance.roomDataUpdates['room_img'] ?? "",
                      imageColorEntity:
                          RoomData.instance.room.ownerImageColor ??
                              widget.imageColorEntity,
                      specialIdImage:
                          (RoomData.instance.room.ownerSpecialId ?? '') != ''
                              ? widget.specialIdImage
                              : RoomData.instance.room.ownerSpecialId,
                      roomType:
                          RoomData.instance.roomDataUpdates['room_type'] ?? '',
                    );
                  },
                ),
                SizedBox(
                  width: MediaQuery.sizeOf(context).width,
                  height: RoomData.instance.kLayoutMode == LayoutMode.cinemaMode
                      ? ConstantsManager.isTempoApp
                          ? MediaQuery.sizeOf(context).height * 0.375
                          : MediaQuery.sizeOf(context).height * 0.40
                      : null,
                  child: Column(
                    children: [
                      if (RoomData.instance.kLayoutMode ==
                          LayoutMode.cinemaMode)
                        SizedBox(
                          height: ConstantsManager.isTempoApp
                              ? MediaQuery.sizeOf(context).height * 0.375
                              : MediaQuery.sizeOf(context).height * 0.40,
                          child: Stack(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(top: 60.h),
                                child: Image.asset(
                                  AssetsManager.cinemaScreen,
                                  height: 250.h,
                                  scale: 0.2,
                                ),
                              ),
                              if (RoomData.instance.room.ownerId ==
                                  MyDataModel.getInstance().id)
                                Align(
                                  alignment: Alignment.topCenter,
                                  child: IconButton.filled(
                                    style: TextButton.styleFrom(
                                      backgroundColor: ColorManager.white
                                          .withValues(alpha: 0.3),
                                      maximumSize: Size(30.w, 30.h),
                                      minimumSize: Size(30.w, 30.h),
                                      padding: EdgeInsets.zero,
                                    ),
                                    onPressed: () async {
                                      if (HiveManager().getData<bool>(
                                              KeysManager.USER_BOX,
                                              KeysManager
                                                  .ACCEPT_YOUTUBE_TERMS_KEY) ==
                                          null) {
                                        showDialog(
                                          context: context,
                                          builder: (context) {
                                            return PrivacyDialog(
                                              roomId: RoomData
                                                  .instance.room.id
                                                  .toString(),
                                              isFromCinema: true,
                                            );
                                          },
                                        );
                                      } else {
                                        bottomDailog(
                                          context: context,
                                          widget: YoutubeAPISearchDialog(
                                            roomData: RoomData.instance.room,
                                          ),
                                        );
                                      }
                                    },
                                    icon: Icon(
                                      Icons.add,
                                      size: 18.h,
                                      color: ColorManager.white,
                                    ),
                                  ),
                                ),
                              YoutubeView(
                                roowOwnerId:
                                    RoomData.instance.room.ownerId!.toString(),
                                roomId: RoomData.instance.room.id!.toString(),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (RoomData.instance.kLayoutMode == LayoutMode.seats8)
                  SizedBox(
                    height: 180.zH,
                  ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: seatContainer,
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: PkController.showPK,
                  builder: (context, isShowPK, _) {
                    if (isShowPK) {
                      return Align(
                        alignment: Alignment.center,
                        child: PKWidget(
                          scoreBlueTeam: PkController.scoreBlue,
                          scoreRedTem: PkController.scoreRed,
                          isHost: MyDataModel.getInstance().id ==
                              RoomData.instance.room.ownerId,
                          ownerId: RoomData.instance.room.ownerId.toString(),
                          roomId: RoomData.instance.room.id.toString(),
                          notifyRoom: activePK,
                        ),
                      );
                    } else {
                      return const SizedBox();
                    }
                  },
                ),
                SizedBox(
                  height: RoomData.instance.kLayoutMode == LayoutMode.cinemaMode
                      ? ConstantsManager.isTempoApp
                          ? 0.h
                          : 20.h
                      : 10.h,
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      messageList(),
                    ],
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: bottomBar(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<ZegoUIKitUser> audioVideoViewSorter(List<ZegoUIKitUser> users) {
    return users;
  }

  Widget bottomBar() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ZegoLiveAudioRoomBottomBar(
        height: bottomBarHeight,
        buttonSize: zegoLiveButtonSize,
        config: widget.config,
        events: widget.events,
        defaultEndAction: widget.defaultEndAction,
        defaultLeaveConfirmationAction: widget.defaultLeaveConfirmationAction,
        seatManager: widget.seatManager,
        connectManager: widget.connectManager,
        popUpManager: widget.popUpManager,
        prebuiltController: widget.prebuiltController,
        isPluginEnabled: widget.plugins?.isEnabled ?? false,
        avatarBuilder: widget.config.seat.avatarBuilder,
      ),
    );
  }

  Widget messageList() {
    return ZegoLiveAudioRoomInRoomLiveMessageView(
      config: widget.config.inRoomMessage,
      avatarBuilder: widget.config.seat.avatarBuilder,
    );
  }

  Future<void> onTurnOnYourMicrophoneRequest(
      ZegoUIKitReceiveTurnOnLocalMicrophoneEvent event) async {
    ZegoLoggerService.logInfo(
      'onTurnOnYourMicrophoneRequest, event:$event',
      tag: 'audio-room',
      subTag: 'live page',
    );

    if (ZegoUIKit().getLocalUser().microphone.value) {
      ZegoLoggerService.logInfo(
        'microphone is open now, not need request',
        tag: 'audio-room',
        subTag: 'live page',
      );

      return;
    }

    final canMicrophoneTurnOnByOthers = await widget
            .events.audioVideo.onMicrophoneTurnOnByOthersConfirmation
            ?.call(context) ??
        false;
    ZegoLoggerService.logInfo(
      'canMicrophoneTurnOnByOthers:$canMicrophoneTurnOnByOthers',
      tag: 'audio-room',
      subTag: 'live page',
    );
    if (canMicrophoneTurnOnByOthers) {
      ZegoUIKit().turnMicrophoneOn(true);
    }
  }
}
