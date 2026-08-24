// Dart imports:

import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/room/presentation/invite_to_mic/invite_to_mic_screen.dart';
import 'package:general/src/features/room/room.dart';

// Project imports:
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/defines.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/pop_up_manager.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/connect/connect_manager.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/seat/seat_manager.dart';
import 'package:permission_handler/permission_handler.dart';

/// @nodoc
class ZegoLiveAudioRoomPopUpSheetMenu extends StatefulWidget {
  const ZegoLiveAudioRoomPopUpSheetMenu({
    super.key,
    required this.popupItems,
    required this.innerText,
    required this.seatManager,
    required this.connectManager,
    this.onPressed,
  });

  final List<ZegoLiveAudioRoomPopupItem> popupItems;
  final ZegoLiveAudioRoomSeatManager seatManager;
  final ZegoLiveAudioRoomConnectManager connectManager;

  final void Function(ZegoLiveAudioRoomPopupItemValue)? onPressed;
  final ZegoUIKitPrebuiltLiveAudioRoomInnerText innerText;

  @override
  State<ZegoLiveAudioRoomPopUpSheetMenu> createState() =>
      _ZegoLiveAudioRoomPopUpSheetMenuState();
}

/// @nodoc
class _ZegoLiveAudioRoomPopUpSheetMenuState
    extends State<ZegoLiveAudioRoomPopUpSheetMenu> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: widget.popupItems.length,
          itemBuilder: (context, index) {
            final popupItem = widget.popupItems[index];
            return popUpItemWidget(index, popupItem);
          },
        ),
      );
    });
  }

  Widget popUpItemWidget(int index, ZegoLiveAudioRoomPopupItem popupItem) {
    return GestureDetector(
      onTap: popupItem.onPressed ??
          () async {
            ZegoLoggerService.logInfo(
              'click ${popupItem.text} with ${popupItem.data}',
              tag: 'audio-room',
              subTag: 'pop-up sheet',
            );

            Navigator.of(
              context,
              rootNavigator: widget.seatManager.config.rootNavigator,
            ).pop();

            if (ZegoLiveAudioRoomPopupItemValue.takeOnSeat.index ==
                popupItem.index) {
              if (popupItem.data as int == 0 &&
                  (MyDataModel.getInstance().id !=
                      RoomData.instance.room.ownerId)) {
                Methods.showToast(
                  context,
                  message: StringManager.ownerSeat.tr(),
                  isError: true,
                );
              } else {
                final status = await Permission.microphone.status;
                if (status.isGranted) {
                  di<OnRoomBloc>().add(
                    UpMicEvent(
                      roomId: RoomData.instance.room.id.toString(),
                      isSwitch: false,
                      userId: MyDataModel.getInstance().id.toString(),
                      position: popupItem.data.toString(),
                    ),
                  );
                } else {
                  showDialog(
                    context: navKey.currentState!.context,
                    builder: (_) {
                      return AnimatedDialog(
                        title: StringManager.MicPermission.tr(),
                        description: StringManager.MicPermissionDescription.tr(),
                        conText: StringManager.settings.tr(),
                        isHideConfirm: false,
                        onTapCancel: () =>
                            Navigator.pop(navKey.currentState!.context),
                        onTap: () async {
                          await openAppSettings().then((v) {
                            if (v) {
                              di<OnRoomBloc>().add(
                                UpMicEvent(
                                  roomId: RoomData.instance.room.id.toString(),
                                  isSwitch: false,
                                  userId:
                                      MyDataModel.getInstance().id.toString(),
                                  position: popupItem.data.toString(),
                                ),
                              );
                              Navigator.pop(navKey.currentState!.context);
                            }
                          });
                        },
                      );
                    },
                  );
                }
              }
            } else if (ZegoLiveAudioRoomPopupItemValue.takeOffSeat.index ==
                popupItem.index) {
              // clear popup sheet info
              widget.seatManager
                  .setKickSeatDialogInfo(KickSeatDialogInfo.empty());
              await widget.seatManager.kickSeat(popupItem.data as int);
            } else if (ZegoLiveAudioRoomPopupItemValue.switchSeat.index ==
                popupItem.index) {
              if (popupItem.data as int == 0 &&
                  (MyDataModel.getInstance().id !=
                      RoomData.instance.room.ownerId)) {
                Methods.showToast(
                  context,
                  message: StringManager.ownerSeat.tr(),
                  isError: true,
                );
              } else {
                di<OnRoomBloc>().add(
                  UpMicEvent(
                    roomId: RoomData.instance.room.id.toString(),
                    isSwitch: true,
                    userId: MyDataModel.getInstance().id.toString(),
                    position: popupItem.data.toString(),
                  ),
                );
              }
            } else if (ZegoLiveAudioRoomPopupItemValue.leaveSeat.index ==
                popupItem.index) {
              di<OnRoomBloc>().add(
                LeaveMicEvent(
                  roomId: RoomData.instance.room.id.toString(),
                  userId: MyDataModel.getInstance().id.toString(),
                ),
              );
            } else if (ZegoLiveAudioRoomPopupItemValue.muteSeat.index ==
                popupItem.index) {
              await widget.seatManager.muteSeat(
                popupItem.data as int,
                muted: true,
              );
            } else if (ZegoLiveAudioRoomPopupItemValue.inviteLink.index ==
                popupItem.index) {
              if (popupItem.data['isAdmin'] != true) {
                ZegoUIKitPrebuiltLiveAudioRoomController()
                    .seat
                    .host
                    .open(targetIndex: popupItem.data['index'] as int);
              }
              bottomDailog(
                context: context,
                widget: SelectUserToMicDialog(
                  roomOwnerId:
                      int.parse(RoomData.instance.room.ownerId.toString()),
                  seatIndex: popupItem.data['index'].toString(),
                ),
              );
            } else if (ZegoLiveAudioRoomPopupItemValue.assignCoHost.index ==
                popupItem.index) {
              await widget.seatManager.assignCoHost(
                roomID: widget.seatManager.roomID,
                targetUser:
                    ZegoUIKit().getUser(popupItem.data as String? ?? ''),
              );
            } else if (ZegoLiveAudioRoomPopupItemValue.revokeCoHost.index ==
                popupItem.index) {
              await widget.seatManager.revokeCoHost(
                roomID: widget.seatManager.roomID,
                targetUser:
                    ZegoUIKit().getUser(popupItem.data as String? ?? ''),
              );
            } else if (ZegoLiveAudioRoomPopupItemValue.lockSeatSeat.index ==
                popupItem.index) {
              di<OnRoomBloc>().add(LockMicEvent(
                  roomId: RoomData.instance.room.id.toString(),
                  position: popupItem.data.toString(),
                  context: context));
            } else if (ZegoLiveAudioRoomPopupItemValue.unLockSeat.index ==
                popupItem.index) {
              ZegoUIKitPrebuiltLiveAudioRoomController()
                  .seat
                  .host
                  .open(targetIndex: popupItem.data as int);
              di<OnRoomBloc>().add(UnLockMicEvent(
                  roomId: RoomData.instance.room.id.toString(),
                  position: popupItem.data.toString(),
                  context: context));
            } else if (ZegoLiveAudioRoomPopupItemValue.cancel.index ==
                popupItem.index) {
              /// do nothing
            } else if (popupItem.index >=
                ZegoLiveAudioRoomPopupItemValue.customStartIndex.index) {
              /// custom menu
              popupItem.onPressed?.call();
            }

            widget.onPressed?.call(
              ZegoLiveAudioRoomPopupItemValueExtension.fromIndex(
                  popupItem.index),
            );
          },
      child: Container(
        width: MediaQuery.sizeOf(context).width,
        height: 100.zR,
        decoration: BoxDecoration(
          border: (index == (widget.popupItems.length - 1))
              ? null
              : Border(
                  bottom: BorderSide(
                    width: 1,
                    color: Colors.grey.withValues(alpha: (0.3)),
                  ),
                ),
        ),
        child: Center(
          child: Text(
            popupItem.text,
            style: TextStyle(
              fontSize: 28.zR,
              fontWeight: FontWeight.w400,
              color: ColorManager.blackColor,
            ),
          ),
        ),
      ),
    );
  }
}

void showPopUpSheet({
  required String userID,
  required BuildContext context,
  required List<ZegoLiveAudioRoomPopupItem> popupItems,
  required ZegoUIKitPrebuiltLiveAudioRoomInnerText innerText,
  required ZegoLiveAudioRoomSeatManager seatManager,
  required ZegoLiveAudioRoomConnectManager connectManager,
  required ZegoLiveAudioRoomPopUpManager popUpManager,
}) {
  final key = DateTime.now().millisecondsSinceEpoch;
  popUpManager.addAPopUpSheet(key);

  seatManager.setPopUpSheetVisible(true);

  final takeOffSeatItemIndex = popupItems.indexWhere(
    (popupItem) =>
        popupItem.index == ZegoLiveAudioRoomPopupItemValue.takeOffSeat.index,
  );
  if (-1 != takeOffSeatItemIndex) {
    /// seat user leave, will auto pop this sheet
    seatManager.setKickSeatDialogInfo(
      KickSeatDialogInfo(
        userIndex: popupItems[takeOffSeatItemIndex].data as int,
        userID: userID,
      ),
    );
  }

  showModalBottomSheet(
    barrierColor: ZegoUIKitDefaultTheme.viewBarrierColor,
    backgroundColor: ColorManager.transparent,
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(32.0.zR),
        topRight: Radius.circular(32.0.zR),
      ),
    ),
    isDismissible: true,
    isScrollControlled: true,
    builder: (BuildContext context) {
      return Container(
        width: MediaQuery.sizeOf(context).width,
        decoration: const BoxDecoration(
          color: ColorManager.white,
        ),
        child: AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 50),
          child: Container(
            height: (popupItems.length * 101).zR,
            padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
            child: ZegoLiveAudioRoomPopUpSheetMenu(
              popupItems: popupItems,
              innerText: innerText,
              seatManager: seatManager,
              connectManager: connectManager,
            ),
          ),
        ),
      );
    },
  ).whenComplete(() {
    final takeOffSeatItemIndex = popupItems.indexWhere(
      (popupItem) =>
          popupItem.index == ZegoLiveAudioRoomPopupItemValue.takeOffSeat.index,
    );
    if (-1 != takeOffSeatItemIndex) {
      /// clear kickSeatDialogInfo
      if (seatManager.kickSeatDialogInfo.isExist(
        userID: seatManager.seatsUserMapNotifier
                .value[seatManager.kickSeatDialogInfo.userIndex.toString()] ??
            '',
        userIndex: seatManager.kickSeatDialogInfo.userIndex,
        allSame: true,
      )) {
        ZegoLoggerService.logInfo(
          'clear seat dialog info when popup sheet complete',
          tag: 'audio-room',
          subTag: 'seat manager',
        );
        seatManager.kickSeatDialogInfo.clear();
      }
    }

    popUpManager.removeAPopUpSheet(key);
    seatManager.setPopUpSheetVisible(false);
  });
}
