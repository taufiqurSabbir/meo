import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/gifts/view/gift_room_page.dart';
import 'package:general/src/features/room/presentation/manager/kickout_manger/kickout_bloc.dart';
import 'package:general/src/features/room/presentation/manager/kickout_manger/kickout_events.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/message/input_board.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/core_managers.dart';
import 'widgets/button_widget.dart';
import 'widgets/follow_button.dart';
import 'widgets/time_widget.dart';

class ProfileButtonBar extends StatelessWidget {
  final EnterRoomModel roomData;
  final UserInRoomModel userData;
  final bool? halfImageProfile;

  ProfileButtonBar({
    super.key,
    required this.roomData,
    required this.userData,
    required this.halfImageProfile,
  });

  bool iAmAdmin = false;
  bool isAdmin = false;
  @override
  Widget build(BuildContext context) {
    bool iAmOwner = roomData.ownerId == MyDataModel.getInstance().id;
    return BlocBuilder<AdminRoomBloc, AdminRoomStates>(
      bloc: di<AdminRoomBloc>(),
      builder: (context, state) {
        iAmAdmin =
            state.admins.any((user) => user.id == MyDataModel.getInstance().id);
        isAdmin = state.admins.any((user) => user.id == userData.id);
        return Column(
          children: [
            if (MyDataModel.getInstance().id != userData.id)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ButtonWidget(
                    title: Column(
                      children: [
                        Image.asset(
                          AssetsManager.mention,
                          height: 30.h,
                          width: 30.w,
                        ),
                        2.hBox,
                        TextWidget(
                          '@',
                          style: context.bodyMedium.copyWith(
                            fontSize: 16.sp,
                            color: (halfImageProfile == true &&
                                        (userData.profileFrameId ?? '')
                                            .isNotEmpty) ||
                                    (userData.profileFrameId ?? '').isEmpty
                                ? ColorManager.grey
                                : ColorManager.grey,
                          ),
                        ),
                      ],
                    ),
                    height: 30,
                    width: 70.w,
                    fontSize: 10,
                    isFittedBox: false,
                    paddingButton: context.paddingZero(),
                    backgroundColor: ColorManager.transparent,
                    borderColor: ColorManager.transparent,
                    titleColor: ColorManager.primary,
                    onPressed: () {
                      String name = userData.name?.replaceAll(" ", "_") ?? "";
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        ZegoLiveAudioRoomInRoomMessageInputBoard(
                          mention: "@$name",
                          innerText: ZegoUIKitPrebuiltLiveAudioRoomInnerText(),
                        ),
                      );
                    },
                  ),
                  ButtonWidget(
                    title: Column(
                      children: [
                        Image.asset(
                          " AssetsManager.chatRoom",
                          height: 30.h,
                          width: 30.w,
                        ),
                        5.hBox,
                        TextWidget(
                          StringManager.chat.tr(),
                          style: context.bodyMedium.copyWith(
                            color: (halfImageProfile == true &&
                                        (userData.profileFrameId ?? '')
                                            .isNotEmpty) ||
                                    (userData.profileFrameId ?? '').isEmpty
                                ? ColorManager.grey
                                : ColorManager.grey,
                          ),
                        ),
                      ],
                    ),
                    height: 30,
                    width: 70.w,
                    fontSize: 10,
                    isFittedBox: false,
                    paddingButton: context.paddingZero(),
                    backgroundColor: ColorManager.transparent,
                    borderColor: ColorManager.transparent,
                    titleColor: ColorManager.transparent,
                    onPressed: () {},
                  ),
                  ButtonWidget(
                    title: Column(
                      children: [
                        Image.asset(
                          " AssetsManager.present",
                          height: 30.h,
                          width: 30.w,
                        ),
                        5.hBox,
                        TextWidget(
                          StringManager.gift.tr(),
                          style: context.bodyMedium.copyWith(
                            color: (halfImageProfile == true &&
                                        (userData.profileFrameId ?? '')
                                            .isNotEmpty) ||
                                    (userData.profileFrameId ?? '').isEmpty
                                ? ColorManager.grey
                                : ColorManager.grey,
                          ),
                        ),
                      ],
                    ),
                    height: 30,
                    width: 70,
                    fontSize: 10,
                    isFittedBox: false,
                    paddingButton: context.paddingZero(),
                    backgroundColor: ColorManager.transparent,
                    borderColor: ColorManager.transparent,
                    titleColor: ColorManager.primary,
                    onPressed: () {
                      Navigator.pop(context);
                      bottomDailog(
                        context: context,
                        barrierColor: ColorManager.transparent,
                        widget: GiftScreen(
                          roomData: roomData,
                          userId: userData.id.toString(),
                          myDataModel: MyDataModel.getInstance(),
                          userImage: userData.image ?? '',
                          userName: userData.name ?? '',
                          users: null,
                          isSingleUser: true,
                          isRoom: true,
                        ),
                      );
                    },
                  ),
                  FollowButton(
                    userData: userData,
                  ),
                ],
              ),
            10.hBox,
            Container(
              height: 1,
              width: ScreenUtil().screenWidth,
              margin: context.paddingSymmetric(horizontal: 10),
              color: Colors.grey.withValues(alpha: 0.3),
            ),
            10.hBox,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                if (iAmOwner && userData.id != MyDataModel.getInstance().id)
                  isAdmin
                      ? InkWell(
                          onTap: () {
                            di<AdminRoomBloc>().add(
                              RemoveAdminEvent(
                                ownerId: roomData.ownerId.toString(),
                                userId: userData.id.toString(),
                                name: userData.name.toString(),
                                context: context,
                                roomId: RoomData.instance.room.id.toString(),
                              ),
                            );
                            context.popRoute();
                          },
                          child: RoomProfileButtonWidget(
                            image: AssetsManager.userBlock,
                            title: '',
                            size: 26.h,
                          ),
                        )
                      : InkWell(
                          onTap: () {
                            di<AdminRoomBloc>().add(
                              AddAdminEvent(
                                ownerId: roomData.ownerId.toString(),
                                userId: userData.id.toString(),
                                context: context,
                                name: userData.name ?? '',
                                roomId: RoomData.instance.room.id.toString(),
                              ),
                            );

                            context.popRoute();
                          },
                          child: RoomProfileButtonWidget(
                            image: AssetsManager.userAdmin,
                            title: '',
                            size: 26.h,
                          ),
                        ),
                if (userData.id != roomData.ownerId &&
                        userData.id != MyDataModel.getInstance().id &&
                        iAmOwner ||
                    (iAmAdmin &&
                        isAdmin == false &&
                        userData.id != roomData.ownerId))
                  InkWell(
                    onTap: () {
                      showTimeDialog(context);
                    },
                    child: RoomProfileButtonWidget(
                      image: AssetsManager.banFromRoom,
                      title: '',
                      size: 26.h,
                    ),
                  ),
                if (userData.id != roomData.ownerId &&
                    userData.id != MyDataModel.getInstance().id &&
                    (iAmOwner ||
                        (iAmAdmin &&
                            isAdmin == false &&
                            userData.id != roomData.ownerId)) &&
                    ZegoUIKit()
                            .getMicrophoneStateNotifier(userData.id.toString())
                            .value ==
                        true)
                  InkWell(
                    onTap: () {
                      ZegoUIKit().turnMicrophoneOn(
                        false,
                        userID: userData.id.toString(),
                        muteMode: false,
                      );
                      context.popRoute();
                    },
                    child: RoomProfileButtonWidget(
                      image: AssetsManager.muteUser,
                      title: '',
                      size: 26.h,
                    ),
                  ),
                if (iAmOwner ||
                    userData.id == MyDataModel.getInstance().id ||
                    (iAmAdmin &&
                        isAdmin == false &&
                        userData.id != roomData.ownerId))
                  InkWell(
                    onTap: () async {
                      if (iAmOwner &&
                          userData.id == MyDataModel.getInstance().id) {
                        di<OnRoomBloc>().add(
                          LeaveMicEvent(
                            roomId: RoomData.instance.room.id.toString(),
                            userId: MyDataModel.getInstance().id.toString(),
                          ),
                        );
                      } else {
                        ZegoLiveAudioRoomManagers().seatManager?.takeOffSeat(
                              ZegoUIKitPrebuiltLiveAudioRoomController()
                                  .seat
                                  .getSeatIndexByUserID(userData.id.toString()),
                              isForce: true,
                            );
                      }
                      context.popRoute();
                    },
                    child: RoomProfileButtonWidget(
                      image: AssetsManager.downArrow,
                      title: '',
                      size: 26.h,
                    ),
                  ),
              ],
            ),
            15.hBox,
          ],
        );
      },
    );
  }

  Future<void> showTimeDialog(BuildContext context) async {
    String? selectedValue;

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return AnimatedDialog(
          title: StringManager.ban.tr(),
          onTap: () {
            Navigator.pop(context);
            Navigator.pop(context);
            if (selectedValue == StringManager.fiveMin) {
              di<KickoutBloc>().add(
                KickOutUser(
                  ownerId: roomData.ownerId.toString(),
                  roomId: roomData.id.toString(),
                  userId: userData.id.toString(),
                  minutes: "5",
                ),
              );
            } else if (selectedValue == StringManager.fiftyMin) {
              di<KickoutBloc>().add(
                KickOutUser(
                  ownerId: roomData.ownerId.toString(),
                  roomId: roomData.id.toString(),
                  userId: userData.id.toString(),
                  minutes: "15",
                ),
              );
            } else if (selectedValue == StringManager.thirtyMin) {
              di<KickoutBloc>().add(
                KickOutUser(
                  ownerId: roomData.ownerId.toString(),
                  roomId: roomData.id.toString(),
                  userId: userData.id.toString(),
                  minutes: "30",
                ),
              );
            } else if (selectedValue == StringManager.sixtyMin) {
              di<KickoutBloc>().add(
                KickOutUser(
                  ownerId: roomData.ownerId.toString(),
                  roomId: roomData.id.toString(),
                  userId: userData.id.toString(),
                  minutes: "60",
                ),
              );
            } else if (selectedValue == StringManager.twenyFourMin) {
              di<KickoutBloc>().add(
                KickOutUser(
                  ownerId: roomData.ownerId.toString(),
                  roomId: roomData.id.toString(),
                  userId: userData.id.toString(),
                  minutes: "1440",
                ),
              );
            }
          },
          child: TimeWidget(
            onSelected: (_) => selectedValue = _,
          ),
        );
      },
    );
  }
}
