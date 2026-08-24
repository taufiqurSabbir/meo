// Flutter imports:
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/room/room.dart';

// Project imports:
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/audio_video/audio_room_layout.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/audio_video/defines.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/defines.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/pop_up_manager.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/pop_up_sheet_menu.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/connect/connect_manager.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/seat/seat_manager.dart';

/// @nodoc
class ZegoLiveAudioRoomSeatForeground extends StatefulWidget {
  final Size size;
  final ZegoUIKitUser? user;
  final Map<String, dynamic> extraInfo;

  final ZegoLiveAudioRoomSeatManager seatManager;
  final ZegoLiveAudioRoomConnectManager connectManager;
  final ZegoLiveAudioRoomPopUpManager popUpManager;
  final ZegoUIKitPrebuiltLiveAudioRoomConfig config;
  final ZegoUIKitPrebuiltLiveAudioRoomEvents events;
  final ZegoUIKitPrebuiltLiveAudioRoomController? prebuiltController;

  const ZegoLiveAudioRoomSeatForeground({
    super.key,
    this.user,
    this.extraInfo = const {},
    this.prebuiltController,
    required this.size,
    required this.seatManager,
    required this.connectManager,
    required this.popUpManager,
    required this.config,
    required this.events,
  });

  @override
  State<ZegoLiveAudioRoomSeatForeground> createState() =>
      _ZegoLiveAudioRoomSeatForegroundState();
}

/// @nodoc
class _ZegoLiveAudioRoomSeatForegroundState
    extends State<ZegoLiveAudioRoomSeatForeground> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (HomePage.isConnectToInternet) {
          if (widget.user?.id == null) {
            final index = int.tryParse(
                    widget.extraInfo[layoutGridItemIndexKey].toString()) ??
                -1;
            final bool isSeatLocked =
                RoomData.instance.unavailableSeats.value.contains(index);
            final bool isUserNotHost =
                MyDataModel.getInstance().id != RoomData.instance.room.ownerId;
            final bool isUserNotAdmin = !RoomData.instance.adminsInRoom
                .containsKey(MyDataModel.getInstance().id.toString());

            if (isSeatLocked && isUserNotHost && isUserNotAdmin) {
              Methods.showToast(
                context,
                isError: true,
                message: StringManager.lockedSeat,
              );
            } else {
              onClicked();
            }
            // }
          } else {
            bottomDailog(
              context: navKey.currentState!.context,
              widget: UserRoomProfile(
                userId: widget.user!.id,
                roomData: RoomData.instance.room,
              ),
            );
          }
        } else {
          Methods.showToast(
            context,
            isError: true,
            message: StringManager.pleaseCheckInternet.tr(),
          );
        }
      },
      child: Container(
        color: ColorManager.transparent,
        child: foreground(
          context,
          widget.size,
          ZegoUIKit().getUser(widget.user?.id ?? ''),
          widget.extraInfo,
        ),
      ),
    );
  }

  Widget foreground(
    BuildContext context,
    Size size,
    ZegoUIKitUser? user,
    Map<String, dynamic> extraInfo,
  ) {
    final customForeground = widget.config.seat.foregroundBuilder?.call(
      context,
      widget.size,
      ZegoUIKit().getUser(widget.user?.id ?? ''),
      widget.extraInfo,
    );

    return !widget.config.seat.keepOriginalForeground &&
            null != customForeground
        ? customForeground
        : LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Positioned(
                    bottom: 0,
                    child: userName(context, constraints.maxWidth),
                  ),
                  if (widget.seatManager.isAttributeHost(user))
                    Positioned(
                      top: seatItemHeight -
                          seatUserNameFontSize -
                          seatHostFlagHeight -
                          3.zR, //  spacing
                      child: hostFlag(context, constraints.maxWidth),
                    )
                  else
                    Container(),
                  if (widget.seatManager.isCoHost(user))
                    Positioned(
                      top: seatItemHeight -
                          seatUserNameFontSize -
                          seatHostFlagHeight -
                          3.zR, //  spacing
                      child: coHostFlag(context, constraints.maxWidth),
                    )
                  else
                    Container(),
                  ...null == widget.user ? [] : [microphoneOffFlag()],
                  customForeground ?? Container(),
                ],
              );
            },
          );
  }

  void onClicked() {
    final index =
        int.tryParse(widget.extraInfo[layoutGridItemIndexKey].toString()) ?? -1;
    if (-1 == index) {
      ZegoLoggerService.logInfo(
        'ERROR!!! click seat index is invalid',
        tag: 'audio-room',
        subTag: 'foreground',
      );
      return;
    }

    if (widget.events.seat.onClicked != null) {
      ZegoLoggerService.logInfo(
        'WARN!!! click seat event is deal outside',
        tag: 'audio-room',
        subTag: 'foreground',
      );

      widget.events.seat.onClicked!.call(index, widget.user);
      return;
    }

    final popupItems = <ZegoLiveAudioRoomPopupItem>[];

    final isEmptySeat = null == widget.user;

    void addPopUpItemWithFilterConfig(ZegoLiveAudioRoomPopupItem item) {
      if (widget.config.popUpMenu.seatClicked.hiddenMenus.contains(
          ZegoLiveAudioRoomPopupItemValueExtension.fromIndex(item.index))) {
        ZegoLoggerService.logInfo(
          'pop up menu of ${item.text} is hide by \'config.popUpMenu.seatClicked.hiddenMenus\', '
          'which is ${widget.config.popUpMenu.seatClicked.hiddenMenus}',
          tag: 'audio-room',
          subTag: 'foreground',
        );

        return;
      }

      popupItems.add(item);
    }

    final localUser = ZegoUIKit().getLocalUser();
    final seatManager = widget.seatManager;
    final isHost = MyDataModel.getInstance().id.toString() ==
        RoomData.instance.room.ownerId.toString();
    final isAdmin = RoomData.instance.adminsInRoom.containsKey(localUser.id);
    final isOnSeat = seatManager.getIndexByUserID(localUser.id) != -1;
    final isSeatLocked =
        RoomData.instance.unavailableSeats.value.contains(index);
    final isHostSeat = seatManager.isAHostSeat(index);
    final seatUser = seatManager.getUserByIndex(index);
    final isSelf = seatUser?.id == localUser.id;
    final isRoomOwner =
        seatUser?.id.toString() == RoomData.instance.room.ownerId.toString();

    void addInviteToMic(int index, {required bool isAdmin}) {
      addPopUpItemWithFilterConfig(ZegoLiveAudioRoomPopupItem(
        ZegoLiveAudioRoomPopupItemValue.inviteLink.index,
        StringManager.inviteToTheMic.tr(),
        data: {'index': index, 'isAdmin': isAdmin},
      ));
    }

    void addLockUnlockSeat(int index, bool isSeatLocked, BuildContext context) {
      if (isSeatLocked) {
        addPopUpItemWithFilterConfig(
          ZegoLiveAudioRoomPopupItem(
            ZegoLiveAudioRoomPopupItemValue.unLockSeat.index,
            StringManager.unLockSeat.tr(),
            data: index,
          ),
        );
      } else {
        addPopUpItemWithFilterConfig(ZegoLiveAudioRoomPopupItem(
          ZegoLiveAudioRoomPopupItemValue.lockSeatSeat.index,
          StringManager.lockSeat.tr(),
          data: index,
        ));
      }
    }

    void addSwitchOrTakeSeat(int index, bool isOnSeat) {
      final text = isOnSeat
          ? StringManager.switchSeat.tr()
          : StringManager.takeOnSeat.tr();

      final value = isOnSeat
          ? ZegoLiveAudioRoomPopupItemValue.switchSeat.index
          : ZegoLiveAudioRoomPopupItemValue.takeOnSeat.index;

      addPopUpItemWithFilterConfig(ZegoLiveAudioRoomPopupItem(
        value,
        text,
        data: index,
      ));
    }

    void handleUserSeatOptions(
      int index,
      bool isOnSeat,
      bool isSeatLocked,
      bool isHostSeat,
    ) {
      if (!seatManager.isAHostSeat(index) || (isHost && isHostSeat)) {
        if (isOnSeat) {
          if (widget.config.seat.canAutoSwitchOnClicked?.call(index) ?? true) {
            seatManager.switchToSeat(index);
          } else {
            addSwitchOrTakeSeat(index, true);
          }
        } else if (!isSeatLocked) {
          addSwitchOrTakeSeat(index, false);
        } else if (isSeatLocked && isHostSeat && isHost) {
          addSwitchOrTakeSeat(index, false);
        }
      }
    }

    void addRemoveAndMuteOptions(int index, dynamic seatUser) {
      final name = seatUser?.name ?? '';
      addPopUpItemWithFilterConfig(ZegoLiveAudioRoomPopupItem(
        ZegoLiveAudioRoomPopupItemValue.takeOffSeat.index,
        widget.config.innerText.removeSpeakerMenuDialogButton
            .replaceFirst(widget.config.innerText.param_1, name),
        data: index,
      ));
      addPopUpItemWithFilterConfig(ZegoLiveAudioRoomPopupItem(
        ZegoLiveAudioRoomPopupItemValue.muteSeat.index,
        widget.config.innerText.muteSpeakerMenuDialogButton
            .replaceFirst(widget.config.innerText.param_1, name),
        data: index,
      ));
    }

    void handleOccupiedSeat({
      required bool isHost,
      required bool isAdmin,
      required bool isSelf,
      required bool isRoomOwner,
      required int index,
      required BuildContext context,
      required seatUser,
    }) {
      if ((isHost || isAdmin) && !isSelf) {
        if (!isRoomOwner) {
          addRemoveAndMuteOptions(index, seatUser);
        }
      } else if (isSelf) {
        addPopUpItemWithFilterConfig(ZegoLiveAudioRoomPopupItem(
          ZegoLiveAudioRoomPopupItemValue.leaveSeat.index,
          widget.config.innerText.leaveSeatDialogInfo.title,
        ));
      }
    }

    void handleEmptySeat({
      required bool isHost,
      required bool isAdmin,
      required bool isSeatLocked,
      required bool isOnSeat,
      required bool isHostSeat,
      required int index,
      required BuildContext context,
    }) {
      if ((isHost || isAdmin) && !isHostSeat) {
        addInviteToMic(index, isAdmin: false);
        addLockUnlockSeat(index, isSeatLocked, context);
        addSwitchOrTakeSeat(index, isOnSeat);
      } else {
        handleUserSeatOptions(index, isOnSeat, isSeatLocked, isHostSeat);
      }
    }

    if (isEmptySeat) {
      RoomScreenState.currentIndex = index;
      handleEmptySeat(
        isHost: isHost,
        isAdmin: isAdmin,
        isSeatLocked: isSeatLocked,
        isOnSeat: isOnSeat,
        isHostSeat: isHostSeat,
        index: index,
        context: context,
      );
    } else {
      handleOccupiedSeat(
        isHost: isHost,
        isAdmin: isAdmin,
        isSelf: isSelf,
        isRoomOwner: isRoomOwner,
        index: index,
        context: context,
        seatUser: seatUser,
      );
    }

    addCustomPopMenuItems(
      seatIndex: index,
      currentPopupItems: popupItems,
    );

    if (popupItems.isEmpty) {
      return;
    }

    popupItems.add(ZegoLiveAudioRoomPopupItem(
      ZegoLiveAudioRoomPopupItemValue.cancel.index,
      StringManager.cancel.tr(),
    ));

    showPopUpSheet(
      context: context,
      userID: widget.user?.id ?? '',
      popupItems: popupItems,
      seatManager: widget.seatManager,
      connectManager: widget.connectManager,
      popUpManager: widget.popUpManager,
      innerText: widget.config.innerText,
    );
  }

  void addCustomPopMenuItems({
    required int seatIndex,
    required List<ZegoLiveAudioRoomPopupItem> currentPopupItems,
  }) {
    int addCustomPopUpMenu({
      required int menuStartIndex,
      required List<ZegoLiveAudioRoomPopUpSeatClickedMenuInfo> extendMenus,
    }) {
      for (var emptyExtendMenu in extendMenus) {
        menuStartIndex += 1;
        final event = ZegoLiveAudioRoomPopUpSeatClickedMenuEvent(
          index: seatIndex,
          isAHostSeat: widget.seatManager.isAHostSeat(seatIndex),
          isRoomSeatLocked: widget.seatManager.isRoomSeatLockedNotifier.value,
          data: emptyExtendMenu.data,
          localIsCoHost: widget.seatManager.localIsCoHost,
          localRole: widget.seatManager.localRole.value,
          localUser: ZegoUIKit().getLocalUser(),
          targetIsCoHost: widget.seatManager.isCoHost(widget.user),
          targetRole: widget.seatManager.getRole(widget.user),
          targetUser: widget.user,
        );
        currentPopupItems.add(
          ZegoLiveAudioRoomPopupItem(
            menuStartIndex,
            emptyExtendMenu.title,
            data: emptyExtendMenu.data,
            onPressed: () {
              emptyExtendMenu.onClicked.call(event);
            },
          ),
        );
      }
      return menuStartIndex;
    }

    var customIndex = ZegoLiveAudioRoomPopupItemValue.customStartIndex.index;
    if ((null == widget.user) &&
        !RoomData.instance.unavailableSeats.value.contains(seatIndex)) {
      customIndex = addCustomPopUpMenu(
        menuStartIndex: customIndex,
        extendMenus: widget.config.popUpMenu.seatClicked.emptyExtendMenus,
      );
    } else {
      if (widget.seatManager.isCoHost(widget.user)) {
        customIndex = addCustomPopUpMenu(
          menuStartIndex: customIndex,
          extendMenus: widget.config.popUpMenu.seatClicked.coHostExtendMenus,
        );
      } else {
        switch (widget.seatManager.getRole(widget.user)) {
          case ZegoLiveAudioRoomRole.host:
            customIndex = addCustomPopUpMenu(
              menuStartIndex: customIndex,
              extendMenus: widget.config.popUpMenu.seatClicked.hostExtendMenus,
            );
            break;
          case ZegoLiveAudioRoomRole.speaker:
            customIndex = addCustomPopUpMenu(
              menuStartIndex: customIndex,
              extendMenus:
                  widget.config.popUpMenu.seatClicked.speakerExtendMenus,
            );
            break;
          case ZegoLiveAudioRoomRole.audience:
            customIndex = addCustomPopUpMenu(
              menuStartIndex: customIndex,
              extendMenus:
                  widget.config.popUpMenu.seatClicked.audienceExtendMenus,
            );
            break;
        }
      }
    }
  }

  Widget hostFlag(BuildContext context, double maxWidth) {
    return ConstrainedBox(
      constraints: BoxConstraints.loose(Size(maxWidth, seatHostFlagHeight)),
      child: Center(
        child: widget.config.seat.hostRoleIcon ??
            ZegoLiveAudioRoomImage.asset(
              ZegoLiveAudioRoomIconUrls.seatHost,
            ),
      ),
    );
  }

  Widget coHostFlag(BuildContext context, double maxWidth) {
    return ConstrainedBox(
      constraints: BoxConstraints.loose(Size(maxWidth, seatHostFlagHeight)),
      child: Center(
        child: widget.config.seat.coHostRoleIcon ??
            ZegoLiveAudioRoomImage.asset(
              ZegoLiveAudioRoomIconUrls.seatCoHost,
            ),
      ),
    );
  }

  Widget userName(BuildContext context, double maxWidth) {
    return SizedBox(
      width: maxWidth,
      child: Text(
        widget.user?.name ?? '',
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: seatUserNameFontSize,
          color: Colors.black,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }

  Widget microphoneOffFlag() {
    return widget.user?.microphone.value ?? false
        ? Container()
        : Positioned(
            top: avatarPosTop,
            left: 0,
            right: 0,
            child: Container(
              width: RoomData.instance.kLayoutMode == LayoutMode.seats8
                  ? 80.zR
                  : seatIconWidth,
              height: RoomData.instance.kLayoutMode == LayoutMode.seats8
                  ? 80.zR
                  : seatIconWidth,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: (0.5)),
              ),
              child: widget.config.seat.microphoneOffIcon ??
                  ZegoLiveAudioRoomImage.asset(
                    ZegoLiveAudioRoomIconUrls.seatMicrophoneOff,
                  ),
            ),
          );
  }
}
