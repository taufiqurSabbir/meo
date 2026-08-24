import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/core/widgets/id_with_copy.dart';
import 'package:general/src/features/room/presentation/charisma/bloc/charisma_bloc.dart';
import 'package:general/src/features/room/presentation/component/buttons/basic_tool/un_lock_room.dart';
import 'package:general/src/features/room/presentation/component/room_header/room_activity/room_activity_screen.dart';
import 'package:general/src/features/room/presentation/component/room_header/room_information/user_row_widget.dart';
import 'package:general/src/features/room/presentation/setting/view/component/type_image_pick_dialog.dart';
import 'package:general/src/features/room/presentation/theme/view/theme_dialog.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/setting/data/model/get_vip_prev.dart';

part '../../admins_in_room/view/admins_room_page.dart';

part 'component/add_room_live_pic.dart';

part 'component/edit_name_intro_screen.dart';

part 'component/hide_room_widget.dart';

part 'widgets/row_builder_widget.dart';

class SettingScreen extends StatelessWidget {
  final EnterRoomModel roomData;

  const SettingScreen({super.key, required this.roomData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(
        title: StringManager.roomInformation.tr(),
        backgroundColor: ColorManager.white,
      ),
      body: Container(
        height: ScreenUtil().screenHeight,
        width: ScreenUtil().screenWidth,
        color: ColorManager.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 10.h,
              color: ColorManager.white,
            ),
            RowBuilderWidget(
              title: StringManager.roomPortrait.tr(),
              onTap: () {},
              lastWidget: Row(
                children: [
                  roomData.ownerId == MyDataModel.getInstance().id
                      ? ValueListenableBuilder(
                          valueListenable: OwnerOfRoom.isEditRoom,
                          builder: (context, editValue, _) {
                            return _AddRoomLivePic(
                              roomCover: RoomData.instance
                                          .roomDataUpdates['room_img'] ==
                                      ''
                                  ? roomData.roomCover ?? ""
                                  : RoomData.instance
                                          .roomDataUpdates['room_img'] ??
                                      "",
                              ownerId: roomData.ownerId.toString(),
                            );
                          })
                      : ValueListenableBuilder(
                          valueListenable: OwnerOfRoom.isEditRoom,
                          builder: (context, editValue, _) {
                            return ImageViewWidget(
                              width: 55.w,
                              height: 55.h,
                              radius: 0.r,
                              boxFit: BoxFit.cover,
                              url: RoomData.instance
                                          .roomDataUpdates['room_img'] ==
                                      ''
                                  ? roomData.roomCover ?? ""
                                  : RoomData.instance
                                          .roomDataUpdates['room_img'] ??
                                      "",
                            );
                          }),
                  5.wBox,
                  if (roomData.ownerId.toString() ==
                      MyDataModel.getInstance().id.toString())
                    Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.grey,
                      size: 14.h,
                    ),
                ],
              ),
            ),
            Container(
              height: 10.h,
              color: ColorManager.white,
            ),
            RowBuilderWidget(
              title: StringManager.roomId.tr(),
              onTap: () {
                Clipboard.setData(
                    ClipboardData(text: roomData.uuidOwnerRoom.toString()));
                Methods.showToast(
                  context,
                  message: StringManager.theTextHasBeenCopied.tr(),
                );
              },
              lastWidget: Row(
                children: [
                  IdWithCopyIcon(
                    needCopyIcon: true,
                    isSpecial: (roomData.ownerSpecialId != null &&
                        (roomData.ownerSpecialId ?? '') != ''),
                    specialImg: roomData.ownerSpecialId ?? '',
                    color: roomData.ownerImageColor?.color,
                    img: roomData.ownerImageColor?.image,
                    idStyle: context.bodyMedium.w400
                        .colorExt(roomData.ownerImageColor?.color != null &&
                                roomData.ownerImageColor?.color?.isNotEmpty ==
                                    true
                            ? Color((int.parse(
                                '${roomData.ownerImageColor?.color?.replaceAll('#', '0xff')}')))
                            : ColorManager.greyColor)
                        .copyWith(height: 0.1, fontSize: 11.sp),
                    userId: roomData.uuidOwnerRoom ?? '',
                  ),
                ],
              ),
            ),
            Container(
              height: 10.h,
              color: ColorManager.white,
            ),
            RowBuilderWidget(
              title: StringManager.roomName.tr(),
              onTap: () {
                if (roomData.ownerId.toString() ==
                    MyDataModel.getInstance().id.toString()) {
                  bottomDailog(
                    context: context,
                    widget: EditNameIntroScreen(
                      room: roomData,
                      title: StringManager.roomName.tr(),
                    ),
                  );
                }
              },
              lastWidget: Row(
                children: [
                  ValueListenableBuilder(
                      valueListenable: OwnerOfRoom.isEditRoom,
                      builder: (context, editValue, _) {
                        return SizedBox(
                          width: 250.w,
                          child: Text(
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                            RoomData.instance.roomDataUpdates['room_name'] == ''
                                ? roomData.roomName ?? ""
                                : RoomData.instance
                                        .roomDataUpdates['room_name'] ??
                                    '',
                            style: context.bodyMedium
                                .colorExt(ColorManager.greyTextColor),
                          ),
                        );
                      }),
                  5.wBox,
                  if (roomData.ownerId.toString() ==
                      MyDataModel.getInstance().id.toString())
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: ColorManager.grey,
                      size: 14.h,
                    ),
                ],
              ),
            ),
            if (roomData.ownerId.toString() ==
                MyDataModel.getInstance().id.toString()) ...[
              Container(
                height: 10.h,
                color: ColorManager.scaffoldBackgroundColor,
              ),
              RowBuilderWidget(
                title: StringManager.roomNotice.tr(),
                onTap: () {
                  bottomDailog(
                    context: context,
                    widget: EditNameIntroScreen(
                      room: roomData,
                      title: StringManager.roomNotice.tr(),
                    ),
                  );
                },
                lastWidget: Row(
                  children: [
                    SizedBox(
                      width: 250.w,
                      child: Text(
                        overflow: TextOverflow.ellipsis,
                        roomData.roomIntro ?? "",
                        textAlign: TextAlign.end,
                        style: context.bodySmall.w700
                            .colorExt(ColorManager.greyTextColor),
                      ),
                    ),
                    5.wBox,
                    Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.grey,
                      size: 14.h,
                    ),
                  ],
                ),
              ),
              Container(
                height: 5.h,
                color: ColorManager.white,
              ),
              RowBuilderWidget(
                title: StringManager.theme.tr(),
                onTap: () {
                  bottomDailog(
                    context: context,
                    widget: ThemePage(ownerId: roomData.ownerId.toString()),
                  );
                },
                lastWidget: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: ColorManager.grey,
                  size: 14.h,
                ),
              ),
              Container(
                height: 5.h,
                color: ColorManager.white,
              ),
              RowBuilderWidget(
                title: StringManager.roomPassword.tr(),
                onTap: () {
                  Navigator.pop(context);
                  if (LockRoomDialog.roomIsLoked) {
                    showDialog(
                      context: context,
                      builder: (context) => AnimatedDialog(
                        title: StringManager.unLockRoom.tr(),
                        description: StringManager.unLockRoomMsg.tr(),
                        onTap: () {
                          di<OnRoomBloc>().add(RemovePassRoomEvent(
                              roomId: roomData.id.toString()));
                          LockRoomDialog.roomIsLoked = false;
                          Navigator.pop(context);
                        },
                      ),
                    );
                  } else {
                    showDialog(
                      context: context,
                      builder: (context) => Dialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32.r),
                        ),
                        insetPadding:
                            const EdgeInsets.symmetric(horizontal: 30),
                        child: const LockRoomDialog(),
                      ),
                    );
                  }
                },
                lastWidget: CupertinoSwitch(
                  activeTrackColor: ColorManager.primary,
                  value: LockRoomDialog.roomIsLoked,
                  onChanged: (value) {
                    Navigator.pop(context);
                    if (LockRoomDialog.roomIsLoked) {
                      showDialog(
                        context: context,
                        builder: (context) => AnimatedDialog(
                          title: StringManager.unLockRoom.tr(),
                          description: StringManager.unLockRoomMsg.tr(),
                          onTap: () {
                            di<OnRoomBloc>().add(RemovePassRoomEvent(
                                roomId: roomData.id.toString()));
                            LockRoomDialog.roomIsLoked = false;
                            Navigator.pop(context);
                          },
                        ),
                      );
                    } else {
                      bottomDailog(
                        context: context,
                        height: ScreenUtil().screenHeight * 0.5,
                        color: ColorManager.transparent,
                        widget: const LockRoomDialog(),
                      );
                    }
                  },
                ),
              ),
              Container(
                height: 5.h,
                color: ColorManager.white,
              ),
              BlocBuilder<CharismaBloc, CharismaState>(
                  bloc: di<CharismaBloc>(),
                  builder: (context, state) {
                    return RowBuilderWidget(
                      title: StringManager.charisma.tr(),
                      onTap: () {
                        context.popRoute();
                        if (PkController.isPK.value ||
                            PkController.showPK.value) {
                          Methods.showToast(
                            context,
                            message: StringManager.closePkFirst.tr(),
                            isError: true,
                          );
                        } else if (RoomData.instance.kLayoutMode ==
                            LayoutMode.cinemaMode) {
                          Methods.showToast(
                            context,
                            message: StringManager.closeCinemaMode.tr(),
                            isError: true,
                          );
                        } else {
                          if (RoomData.instance.runningCinemaMode == true) {
                            Methods.showToast(
                              context,
                              message: StringManager.closeCinemaMode.tr(),
                              isError: true,
                            );
                          } else {
                            di<CharismaBloc>().add(
                              StartCharismaEvent(
                                roomId: roomData.id.toString(),
                              ),
                            );
                            RoomData.instance.runningCinemaMode = false;
                          }
                        }
                      },
                      lastWidget: CupertinoSwitch(
                        activeTrackColor: ColorManager.primary,
                        value: RoomData.instance.isCharismaVisible.value,
                        onChanged: (value) {
                          Navigator.pop(context);
                          if (PkController.isPK.value ||
                              PkController.showPK.value) {
                            Methods.showToast(
                              context,
                              message: StringManager.closePkFirst.tr(),
                              isError: true,
                            );
                          } else if (RoomData.instance.kLayoutMode ==
                              LayoutMode.cinemaMode) {
                            Methods.showToast(
                              context,
                              message: StringManager.closeCinemaMode.tr(),
                              isError: true,
                            );
                          } else {
                            if (RoomData.instance.runningCinemaMode == true) {
                              Methods.showToast(
                                context,
                                message: StringManager.closeCinemaMode.tr(),
                                isError: true,
                              );
                            } else {
                              di<CharismaBloc>().add(
                                StartCharismaEvent(
                                  roomId: roomData.id.toString(),
                                ),
                              );
                              RoomData.instance.runningCinemaMode = false;
                            }
                          }
                        },
                      ),
                    );
                  }),
              RowBuilderWidget(
                title: StringManager.manager.tr(),
                onTap: () {
                  bottomDailog(
                    context: context,
                    widget: AdminsRoomPage(
                      ownerId: roomData.ownerId.toString(),
                    ),
                  );
                },
                lastWidget: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: ColorManager.grey,
                  size: 14.h,
                ),
              ),
              Container(
                height: 5.h,
                color: ColorManager.white,
              ),
              if (ConstantsManager.isShowRoomActivity)
                if ((RoomData.instance.room.ownerId ==
                        MyDataModel.getInstance().id) ||
                    RoomData.instance.adminsInRoom.containsKey(
                        MyDataModel.getInstance().id.toString())) ...[
                  RowBuilderWidget(
                    title: StringManager.roomActivity.tr(),
                    onTap: () {
                      bottomDailog(
                        context: context,
                        widget: const RoomActivityScreen(),
                      );
                    },
                    lastWidget: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: ColorManager.grey,
                      size: 14.h,
                    ),
                  ),
                  Container(
                    height: 5.h,
                    color: ColorManager.white,
                  ),
                ],
              20.hBox,
              if (RoomData.instance.isCharismaVisible.value)
                BlocBuilder<CharismaBloc, CharismaState>(
                  bloc: di<CharismaBloc>(),
                  builder: (context, state) {
                    return ButtonWidget(
                      onPressed: () {
                        di<CharismaBloc>().add(
                          ResetCharismaEvent(
                            roomId: roomData.id.toString(),
                            context: context,
                          ),
                        );
                      },
                      borderColor: ColorManager.baseColor,
                      padding: context.paddingSymmetric(horizontal: 30),
                      title: StringManager.resetCharisma.tr(),
                      isLoading: state.reqStateReset.isLoading,
                    );
                  },
                ),
            ]
          ],
        ),
      ),
    );
  }
}
