// Dart imports:
import 'dart:async';
import 'dart:core';
import 'dart:io' show Platform;
import 'dart:ui';

// Flutter imports:

// Package imports:
import 'package:floating/floating.dart';
import 'package:general/src/core/utils/battery_optimizer.dart';
import 'package:general/src/core/utils/pip_manager.dart';
import 'package:general/src/features/room/room.dart';
import 'package:permission_handler/permission_handler.dart';

// Project imports:
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/dialogs.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/live_page.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/permissions.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/toast.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/core_managers.dart';

import '../../../src/core/index.dart';
import '../../../src/features/auth/domain/entities/my_data_entity.dart';
import 'components/mini_audio.dart';
import 'internal/events.dart';

class ZegoUIKitPrebuiltLiveAudioRoom extends StatefulWidget {
  const ZegoUIKitPrebuiltLiveAudioRoom({
    super.key,
    required this.appID,
    required this.userID,
    required this.userName,
    required this.roomID,
    required this.imageColorEntity,
    required this.specialIdImage,
    required this.config,
    this.appSign = '',
    this.token = '',
    this.events,
    this.fromDynamicLink,
  });

  final int appID;
  final String appSign;
  final String token;
  final String userID;
  final String userName;
  final String roomID;
  final String? specialIdImage;
  final ImageColorEntity? imageColorEntity;
  final ZegoUIKitPrebuiltLiveAudioRoomConfig config;
  final ZegoUIKitPrebuiltLiveAudioRoomEvents? events;
  final bool? fromDynamicLink;

  @override
  State<ZegoUIKitPrebuiltLiveAudioRoom> createState() =>
      _ZegoUIKitPrebuiltLiveAudioRoomState();
}

class _ZegoUIKitPrebuiltLiveAudioRoomState
    extends State<ZegoUIKitPrebuiltLiveAudioRoom> with WidgetsBindingObserver {
  List<StreamSubscription<dynamic>?> subscriptions = [];
  ZegoLiveAudioRoomEventListener? _eventListener;

  ZegoUIKitPrebuiltLiveAudioRoomEvents get events =>
      (widget.events ?? ZegoUIKitPrebuiltLiveAudioRoomEvents())
        ..onLeaveConfirmation ??= defaultLeaveConfirmation;

  @override
  void initState() {
    super.initState();

    ZegoLiveAudioRoomPipController.instance.register(this);
    // checkPermissions();
    ZegoLiveAudioRoomManagers().updateContextQuery(() {
      return context;
    });
    ZegoLiveAudioRoomToast.instance.init(contextQuery: () {
      return context;
    });

    ZegoUIKitPrebuiltLiveAudioRoomController().pip.private.initByPrebuilt(
          config: widget.config,
        );

    if (!LayoutPage.isKeepInRoom.value) {
      correctConfigValue();

      WidgetsBinding.instance.addObserver(this);

      ZegoUIKit().getZegoUIKitVersion().then((version) {
        ZegoLoggerService.logInfo(
          'version: zego_uikit_prebuilt_live_audio_room: 3.15.2; $version, \n'
          'config: ${widget.config}, '
          'events: ${widget.events}, ',
          tag: 'audio-room',
          subTag: 'prebuilt',
        );
      });

      _eventListener = ZegoLiveAudioRoomEventListener(widget.events);
      _eventListener?.init();

      subscriptions
        ..add(ZegoUIKit().getUserJoinStream().listen(onUserJoined))
        ..add(ZegoUIKit().getUserLeaveStream().listen(onUserLeave))
        ..add(ZegoUIKit()
            .getMeRemovedFromRoomStream()
            .listen(onMeRemovedFromRoom))
        ..add(
            ZegoUIKit().getRoomTokenExpiredStream().listen(onRoomTokenExpired))
        ..add(ZegoUIKit().getErrorStream().listen(onUIKitError));

      ZegoLiveAudioRoomManagers().initPluginAndManagers(
        appID: widget.appID,
        appSign: widget.appSign,
        token: widget.token,
        roomID: widget.roomID,
        userID: widget.userID,
        userName: widget.userName,
        config: widget.config,
        events: events,
      );

      ZegoUIKitPrebuiltLiveAudioRoomController().private.initByPrebuilt(
            config: widget.config,
            events: events,
            connectManager: ZegoLiveAudioRoomManagers().connectManager,
            seatManager: ZegoLiveAudioRoomManagers().seatManager,
          );
      ZegoUIKitPrebuiltLiveAudioRoomController().room.private.initByPrebuilt(
            config: widget.config,
            events: events,
            connectManager: ZegoLiveAudioRoomManagers().connectManager,
            seatManager: ZegoLiveAudioRoomManagers().seatManager,
          );
      ZegoUIKitPrebuiltLiveAudioRoomController().user.private.initByPrebuilt(
            config: widget.config,
          );
      ZegoUIKitPrebuiltLiveAudioRoomController().seat.private.initByPrebuilt(
            connectManager: ZegoLiveAudioRoomManagers().connectManager,
            seatManager: ZegoLiveAudioRoomManagers().seatManager,
          );
      ZegoUIKitPrebuiltLiveAudioRoomController()
          .audioVideo
          .private
          .initByPrebuilt(
            seatManager: ZegoLiveAudioRoomManagers().seatManager,
            config: widget.config,
          );

      ZegoLiveAudioRoomManagers().updateContextQuery(() {
        return context;
      });

      /// todo check, not wake from mini page
      ZegoLiveAudioRoomManagers().plugins?.init().then((value) {
        checkPermissions().then((value) async {
          ZegoLoggerService.logInfo(
            'plugins init done',
            tag: 'audio-room',
            subTag: 'prebuilt',
          );

          final status = await Permission.microphone.status;

          if (status.isGranted) {
            await ZegoLiveAudioRoomManagers().seatManager?.initRoleAndSeat();
          } else {
            if (RoomData.instance.room.ownerId ==
                MyDataModel.getInstance().id) {
              showDialog(
                context: navKey.currentState!.context,
                builder: (_) {
                  return AnimatedDialog(
                    title: StringManager.MicPermission.tr(),
                    description: StringManager.MicPermissionDescription.tr(),
                    conText: StringManager.allowMic.tr(),
                    isHideConfirm: false,
                    onTapCancel: () =>
                        Navigator.pop(navKey.currentState!.context),
                    onTap: () async {
                      final result = await openAppSettings();

                      if (result) {
                        await ZegoLiveAudioRoomManagers()
                            .seatManager
                            ?.initRoleAndSeat();
                      }
                      Navigator.pop(navKey.currentState!.context);
                    },
                  );
                },
              );
            }
          }

          // ZegoLiveAudioRoomManagers().seatManager?.init().then((value) {
          //   ZegoLoggerService.logInfo(
          //     'seat manager init done',
          //     tag: 'audio-room',
          //     subTag: 'prebuilt',
          //   );

          //   ZegoLiveAudioRoomManagers().connectManager?.init();
          // });
        });
        ZegoLiveAudioRoomManagers().seatManager?.init().then((value) {
          ZegoLoggerService.logInfo(
            'seat manager init done',
            tag: 'audio-room',
            subTag: 'prebuilt',
          );

          ZegoLiveAudioRoomManagers().connectManager?.init();
        });
      });

      initContext().catchError((e) {
        ZegoLoggerService.logError(
          'initContext exception:$e',
          tag: 'audio-room',
          subTag: 'prebuilt',
        );
      });
    }
    if (LayoutPage.isKeepInRoom.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        LayoutPage.isKeepInRoom.value = false;
      });
    }
  }

  @override
  void dispose() {
    super.dispose();

    WidgetsBinding.instance.removeObserver(this);

    _eventListener?.uninit();

    if (!LayoutPage.isKeepInRoom.value) {
      ZegoLiveAudioRoomManagers().uninitPluginAndManagers();

      uninitContext();

      ZegoUIKitPrebuiltLiveAudioRoomController().private.uninitByPrebuilt();
      ZegoUIKitPrebuiltLiveAudioRoomController()
          .seat
          .private
          .uninitByPrebuilt();
      ZegoUIKitPrebuiltLiveAudioRoomController()
          .room
          .private
          .uninitByPrebuilt();
      ZegoUIKitPrebuiltLiveAudioRoomController()
          .user
          .private
          .uninitByPrebuilt();
      ZegoUIKitPrebuiltLiveAudioRoomController()
          .audioVideo
          .private
          .uninitByPrebuilt();

      PiPManager.safelyDisposePiP();
    } else {
      ZegoLoggerService.logInfo(
        'mini machine state is minimizing, room will not be leave',
        tag: 'audio-room',
        subTag: 'prebuilt',
      );
    }

    for (final subscription in subscriptions) {
      subscription?.cancel();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    ZegoLoggerService.logInfo(
      'didChangeAppLifecycleState $state',
      tag: 'audio-room',
      subTag: 'prebuilt',
    );

    switch (state) {
      case AppLifecycleState.resumed:
        ZegoLiveAudioRoomManagers().plugins?.tryReLogin();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final normalPage = SafeArea(
      top: false,
      left: false,
      right: false,
      bottom: !Platform.isIOS,
      child: ZegoLiveAudioRoomPage(
        appID: widget.appID,
        appSign: widget.appSign,
        userID: widget.userID,
        userName: widget.userName,
        liveID: widget.roomID,
        specialIdImage: widget.specialIdImage,
        imageColorEntity: widget.imageColorEntity,
        config: widget.config,
        events: events,
        defaultEndAction: defaultEndAction,
        defaultLeaveConfirmationAction: defaultLeaveConfirmationAction,
        plugins: ZegoLiveAudioRoomManagers().plugins,
        seatManager: ZegoLiveAudioRoomManagers().seatManager!,
        connectManager: ZegoLiveAudioRoomManagers().connectManager!,
        popUpManager: ZegoLiveAudioRoomManagers().popUpManager,
      ),
    );

    if (Platform.isAndroid) {
      return PiPSwitcher(
        floating:
            ZegoUIKitPrebuiltLiveAudioRoomController().pip.private.floating,
        childWhenDisabled: normalPage,
        childWhenEnabled: ZegoScreenUtilInit(
          designSize: const Size(750, 1334),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return pipPage();
          },
        ),
      );
    } else {
      return normalPage;
    }
  }

  Widget pipPage() {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorManager.black.withValues(alpha: (0.8)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return ZegoMinimizingAudioRoomPage(
            size: Size(300.w, 300.h),
            background: widget.config.pip.android.background ??
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 5.0),
                  child: Container(
                    color: ColorManager.black.withValues(alpha: (0.8)),
                  ),
                ),
            withCircleBorder: false,
            backgroundBuilder: widget.config.seat.backgroundBuilder,
            foregroundBuilder: widget.config.seat.foregroundBuilder,
            avatarBuilder: widget.config.seat.avatarBuilderForPip,
            showMicrophoneButton: false,
            showLeaveButton: false,
            showUserName: false,
            showDevices: false,
            userNameTextColor: widget.config.pip.android.userNameTextColor ??
                ColorManager.white,
            durationConfig: widget.config.duration,
            durationEvents: widget.events?.duration,
          );
        },
      ),
    );
  }

  void correctConfigValue() {
    if (widget.config.bottomMenuBar.maxCount > 10) {
      widget.config.bottomMenuBar.maxCount = 10;
      ZegoLoggerService.logInfo(
        "menu bar buttons limited count's value is exceeding the maximum limit",
        tag: 'audio-room',
        subTag: 'prebuilt',
      );
    }

    for (final rowConfig in widget.config.seat.layout.rowConfigs) {
      if (rowConfig.count < 1) {
        rowConfig.count = 1;
        ZegoLoggerService.logInfo(
          'config column count(${rowConfig.count}) is small than 0, set to 1',
          tag: 'audio-room',
          subTag: 'prebuilt',
        );
      }
    }
    if (widget.config.seat.layout.rowSpacing < 0) {
      widget.config.seat.layout.rowSpacing = 0;
      ZegoLoggerService.logInfo(
        'config row spacing(${widget.config.seat.layout.rowSpacing}) '
        'is not valid, set to 0',
        tag: 'audio-room',
        subTag: 'prebuilt',
      );
    }

    final totalSeatCount = widget.config.seat.layout.rowConfigs
        .fold<int>(0, (totalCount, rowConfig) => totalCount + rowConfig.count);
    final isSeatIndexValid = widget.config.seat.takeIndexWhenJoining >= 0 &&
        widget.config.seat.takeIndexWhenJoining < totalSeatCount;
    if (!isSeatIndexValid) {
      ZegoLoggerService.logInfo(
        'config seat index is not valid, change role to audience '
        'and seat index set to -1',
        tag: 'audio-room',
        subTag: 'prebuilt',
      );
      widget.config.role = ZegoLiveAudioRoomRole.audience;
      widget.config.seat.takeIndexWhenJoining = -1;
    }
    if (widget.config.role == ZegoLiveAudioRoomRole.audience &&
        isSeatIndexValid) {
      ZegoLoggerService.logInfo(
        'audience config should not on seat default, set to -1',
        tag: 'audio-room',
        subTag: 'prebuilt',
      );
      widget.config.seat.takeIndexWhenJoining = -1;
    }
    if (ZegoLiveAudioRoomRole.host != widget.config.role &&
        widget.config.seat.hostIndexes
            .contains(widget.config.seat.takeIndexWhenJoining)) {
      ZegoLoggerService.logInfo(
        "config ${widget.config.role}'s index is not valid, "
        'change role to audience and seat index set to -1',
        tag: 'audio-room',
        subTag: 'prebuilt',
      );
      widget.config.role = ZegoLiveAudioRoomRole.audience;
      widget.config.seat.takeIndexWhenJoining = -1;
    }

    ZegoLoggerService.logInfo(
      'layout config:${widget.config.seat.layout}',
      tag: 'audio-room',
      subTag: 'prebuilt',
    );
  }

  Future<void> checkPermissions() async {
    final status = await Permission.microphone.status;

    if (!status.isGranted) {
      final result = await Permission.microphone.request();

      if (!result.isGranted) {
        if (mounted) {
          await showAppSettingsDialog(
            context,
            widget.config.innerText.microphonePermissionSettingDialogInfo,
            rootNavigator: widget.config.rootNavigator,
            kickOutNotifier: ZegoLiveAudioRoomManagers().kickOutNotifier,
            popUpManager: ZegoLiveAudioRoomManagers().popUpManager,
          );
        } else {
          ZegoLoggerService.logError(
            'checkPermissions, context not mounted',
            tag: 'audio-room',
            subTag: 'prebuilt',
          );
        }
      }
    }
  }

  Future<void> initContext() async {
    assert(widget.userID.isNotEmpty);
    assert(widget.userName.isNotEmpty);
    assert(widget.appID > 0);
    assert(widget.appSign.isNotEmpty || widget.token.isNotEmpty);
    ZegoUIKit().login(widget.userID, widget.userName);

    await ZegoUIKit().setAdvanceConfigs(widget.config.advanceConfigs);

    var enablePlatformView = false;
    if (Platform.isIOS && widget.config.mediaPlayer.supportTransparent) {
      enablePlatformView = true;
    }
    ZegoUIKit()
        .init(
      appID: widget.appID,
      appSign: widget.appSign,
      scenario: ZegoScenario.Broadcast,
      enablePlatformView: enablePlatformView,
    )
        .then((_) async {
      await ZegoUIKit().setAdvanceConfigs(widget.config.advanceConfigs);
      BatteryOptimizer().initialize();

      onContextInit();
    });
  }

  void onContextInit() {
    ZegoUIKit()
      ..turnCameraOn(false)
      ..turnMicrophoneOn(
        widget.config.turnOnMicrophoneWhenJoining,
        muteMode: false,
      )
      ..setAudioOutputToSpeaker(widget.config.useSpeakerWhenJoining)
      ..setAudioVideoResourceMode(ZegoAudioVideoResourceMode.onlyRTC);

    ZegoUIKit()
        .joinRoom(widget.roomID, token: widget.token)
        .then((result) async {
      await onRoomLogin(result);
    });
  }

  Future<void> onRoomLogin(ZegoRoomLoginResult result) async {
    if (result.errorCode != 0) {
      ZegoLoggerService.logError(
        'failed to login room:${result.errorCode},${result.extendedData}',
        tag: 'audio-room',
        subTag: 'prebuilt',
      );
    }
    assert(result.errorCode == 0);

    if ((widget.fromDynamicLink ?? false) &&
        !(RoomData.instance.room.roomPassStatus ?? false)) {
      onEnterRoomFromDynamicLink();
    }

    if ((RoomData.instance.room.roomPassStatus ?? false) &&
        (RoomData.instance.room.ownerId != MyDataModel.getInstance().id)) {
      onEnterRoomSuccess();
    }

    await ZegoLiveAudioRoomManagers().liveDurationManager?.init();

    initBackgroundMedia();
  }

  void initBackgroundMedia() {
    if (ZegoLiveAudioRoomManagers().seatManager?.localRole.value !=
        ZegoLiveAudioRoomRole.host) {
      return;
    }

    if (widget.config.backgroundMedia.path?.isNotEmpty ?? false) {
      ZegoLoggerService.logInfo(
        'try play media:${widget.config.backgroundMedia.path!}, '
        'repeat:${widget.config.backgroundMedia.enableRepeat}',
        tag: 'audio-room',
        subTag: 'prebuilt',
      );
      ZegoUIKit()
          .playMedia(
        filePathOrURL: widget.config.backgroundMedia.path!,
        enableRepeat: widget.config.backgroundMedia.enableRepeat,
      )
          .then((playResult) {
        ZegoLoggerService.logInfo(
          'media play result:${playResult.errorCode}',
          tag: 'audio-room',
          subTag: 'prebuilt',
        );
      });
    }
  }

  Future<void> uninitContext() async {
    await ZegoUIKit().resetSoundEffect();
    await ZegoUIKit().resetBeautyEffect();

    await ZegoUIKit().leaveRoom();

    // await ZegoUIKit().uninit();
  }

  Future<bool> defaultLeaveConfirmation(
    ZegoLiveAudioRoomLeaveConfirmationEvent event,

    /// defaultAction to return to the previous page
    Future<bool> Function() defaultAction,
  ) {
    final endConfirmationEvent = ZegoLiveAudioRoomLeaveConfirmationEvent(
      context: event.context,
    );
    defaultAction() async {
      return defaultLeaveConfirmationAction(endConfirmationEvent);
    }

    return defaultAction.call();
  }

  Future<bool> defaultLeaveConfirmationAction(
    ZegoLiveAudioRoomLeaveConfirmationEvent event,
  ) async {
    if (widget.config.confirmDialogInfo == null ||
        ZegoLiveAudioRoomManagers().seatManager?.localRole.value !=
            ZegoLiveAudioRoomRole.host) {
      return true;
    }

    return showLiveDialog(
      context: event.context,
      title: widget.config.confirmDialogInfo!.title,
      content: widget.config.confirmDialogInfo!.message,
      leftButtonText: widget.config.confirmDialogInfo!.cancelButtonName,
      leftButtonCallback: () {
        try {
          //  pop this dialog
          Navigator.of(
            event.context,
            rootNavigator: widget.config.rootNavigator,
          ).pop(false);
        } catch (e) {
          ZegoLoggerService.logError(
            'leave confirmation left click, '
            'navigator exception:$e, '
            'event:$event',
            tag: 'audio-room',
            subTag: 'prebuilt',
          );
        }
      },
      rightButtonText: widget.config.confirmDialogInfo!.confirmButtonName,
      rightButtonCallback: () {
        try {
          //  pop this dialog
          Navigator.of(
            event.context,
            rootNavigator: widget.config.rootNavigator,
          ).pop(true);
        } catch (e) {
          ZegoLoggerService.logError(
            'leave confirmation left click, '
            'navigator exception:$e, '
            'event:$event',
            tag: 'audio-room',
            subTag: 'prebuilt',
          );
        }
      },
    );
  }

  void defaultEndAction(
    ZegoLiveAudioRoomEndEvent event,
  ) {
    ZegoLoggerService.logInfo(
      'default end event, event:$event',
      tag: 'audio-room',
      subTag: 'prebuilt',
    );

    switch (event.reason) {
      case ZegoLiveAudioRoomEndReason.localLeave:
      case ZegoLiveAudioRoomEndReason.kickOut:
        if (event.isFromMinimizing) {
        } else {
          try {
            Navigator.of(
              context,
              rootNavigator: widget.config.rootNavigator,
            ).pop(true);
          } catch (e) {
            ZegoLoggerService.logError(
              'live end, navigator exception:$e, event:$event',
              tag: 'audio-room',
              subTag: 'prebuilt',
            );
          }
        }
        break;
    }
  }

  void onUserJoined(List<ZegoUIKitUser> users) {
    onInRoomUserAttributesUpdated();

    for (final user in users) {
      ZegoUIKit()
          .getInRoomUserAttributesNotifier(user.id)
          .addListener(onInRoomUserAttributesUpdated);
    }
  }

  void onUserLeave(List<ZegoUIKitUser> users) {
    for (final user in users) {
      ZegoUIKit()
          .getInRoomUserAttributesNotifier(user.id)
          .removeListener(onInRoomUserAttributesUpdated);
    }

    onInRoomUserAttributesUpdated();
  }

  void onRoomTokenExpired(int remainSeconds) {
    widget.events?.room.onTokenExpired?.call(remainSeconds);
  }

  void onMeRemovedFromRoom(String fromUserID) {
    ZegoLoggerService.logInfo(
      'local user removed by $fromUserID',
      tag: 'audio-room',
      subTag: 'prebuilt',
    );

    ZegoLiveAudioRoomManagers().kickOutNotifier.value = true;

    ///more button, member list, dialogs..
    ZegoLiveAudioRoomManagers()
        .popUpManager
        .autoPop(context, widget.config.rootNavigator);

    final endEvent = ZegoLiveAudioRoomEndEvent(
      kickerUserID: fromUserID,
      reason: ZegoLiveAudioRoomEndReason.kickOut,
      isFromMinimizing: false,
    );
    defaultAction() {
      defaultEndAction(endEvent);
    }

    ZegoUIKitPrebuiltLiveAudioRoomController().pip.cancelBackground();

    if (null != events.onEnded) {
      events.onEnded!.call(endEvent, defaultAction);
    } else {
      defaultAction.call();
    }
  }

  void onUIKitError(ZegoUIKitError error) {
    ZegoLoggerService.logError(
      'on uikit error:$error',
      tag: 'audio-room',
      subTag: 'prebuilt',
    );

    events.onError?.call(error);
  }

  void onInRoomUserAttributesUpdated() {
    events.user.onCountOrPropertyChanged?.call(
      ZegoUIKit().getAllUsers(),
    );
  }
}

/// ============================================================================
/// ZegoLiveAudioRoomPipController
/// ===========================================================================
class ZegoLiveAudioRoomPipController {
  ZegoLiveAudioRoomPipController._internal();

  static final ZegoLiveAudioRoomPipController instance =
      ZegoLiveAudioRoomPipController._internal();

  _ZegoUIKitPrebuiltLiveAudioRoomState? _state;
  bool _isRegistered = false;

  void register(_ZegoUIKitPrebuiltLiveAudioRoomState state) {
    if (_isRegistered) return;
    _state = state;
    _isRegistered = true;
  }

  void unregister() {
    _state = null;
    _isRegistered = false;
  }

  Widget? get pipPage => _state?.pipPage();
}
