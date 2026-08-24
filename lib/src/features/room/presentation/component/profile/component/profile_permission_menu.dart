import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/manager/kickout_manger/kickout_bloc.dart';
import 'package:general/src/features/room/presentation/manager/kickout_manger/kickout_events.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/messages/view/input_board.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/message/input_board.dart';
import '../../../../../profile/presentation/profile/view/page/user_profile/user_profile.dart';
import '../widgets/time_widget.dart';

class ProfilePermissionMenu extends StatelessWidget {
  final EnterRoomModel roomData;
  final UserInRoomModel userData;
  final bool? halfImageProfile;

  ProfilePermissionMenu({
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
        iAmAdmin = RoomData.instance.adminsInRoom.containsKey(
          MyDataModel.getInstance().id.toString(),
        );
        isAdmin = RoomData.instance.adminsInRoom.containsKey(
          userData.id.toString(),
        );
        return PopupMenuButton<int>(
          icon: Icon(
            Icons.more_horiz,
            size: 30.sp,
            color: ColorManager.black,
          ),
          onSelected: (value) async {
            if (value == 1) {
              showTimeDialog(context, isAdmin);
            } else if ((value == 2)) {
              ZegoUIKit().turnMicrophoneOn(
                false,
                userID: userData.id.toString(),
                muteMode: false,
              );
              context.popRoute();
            } else if ((value == 4)) {
              if (isAdmin) {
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
              } else {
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
              }
            } else if (value == 5) {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(20.r)),
                ),
                builder: (_) => ReportDialogForUsers(userId: '${userData.id}'),
              );
            } else if (value == 6) {
              String name = userData.name?.replaceAll(" ", "_") ?? "";
              Navigator.pop(context);

              if (MainController.streamType.value == "audio") {
                Navigator.of(context).push(
                  ZegoLiveAudioRoomInRoomMessageInputBoard(
                    mention: "@$name",
                    innerText: ZegoInnerText(),
                  ),
                );
              } else {
                Navigator.of(context).push(
                  ZegoLiveRoomInRoomMessageInputBoard(
                    mention: "@$name",
                  ),
                );
              }
            }
          },
          itemBuilder: (context) => [
            if (userData.id != roomData.ownerId &&
                    userData.id != MyDataModel.getInstance().id &&
                    iAmOwner ||
                (iAmAdmin &&
                    isAdmin == false &&
                    userData.id != roomData.ownerId))
              PopupMenuItem(
                value: 1,
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        AssetsManager.banFromRoom,
                        height: 20.w,
                        width: 20.w,
                        color: ColorManager.white,
                      ),
                      5.wBox,
                      TextWidget(
                        StringManager.ban.tr(),
                        textAlign: TextAlign.center,
                        style: context.bodyMedium
                            .colorExt(ColorManager.whiteColor),
                      ),
                    ],
                  ),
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
              PopupMenuItem(
                value: 2,
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        AssetsManager.muteUser,
                        height: 20.w,
                        width: 20.w,
                        color: ColorManager.white,
                      ),
                      5.wBox,
                      TextWidget(
                        StringManager.muteUser.tr(),
                        textAlign: TextAlign.center,
                        style: context.bodyMedium
                            .colorExt(ColorManager.whiteColor),
                      ),
                    ],
                  ),
                ),
              ),
            if (iAmOwner && userData.id != MyDataModel.getInstance().id)
              PopupMenuItem(
                value: 4,
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        isAdmin
                            ? AssetsManager.userBlock
                            : AssetsManager.userAdmin,
                        height: 20.w,
                        width: 20.w,
                        color: ColorManager.white,
                      ),
                      5.wBox,
                      TextWidget(
                        isAdmin
                            ? StringManager.removeAdmin.tr()
                            : StringManager.addAdmin.tr(),
                        textAlign: TextAlign.center,
                        style: context.bodyMedium
                            .colorExt(ColorManager.whiteColor),
                      ),
                    ],
                  ),
                ),
              ),
            PopupMenuItem(
              value: 5,
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      AssetsManager.dangerIcon,
                      height: 20.w,
                      width: 20.w,
                      color: ColorManager.white,
                    ),
                    5.wBox,
                    TextWidget(
                      StringManager.report.tr(),
                      textAlign: TextAlign.center,
                      style:
                          context.bodyMedium.colorExt(ColorManager.whiteColor),
                    ),
                  ],
                ),
              ),
            ),
            if (MainController.streamType.value == "audio")
              PopupMenuItem(
                value: 6,
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        AssetsManager.mention,
                        height: 20.w,
                        width: 20.w,
                        color: ColorManager.white,
                      ),
                      5.wBox,
                      TextWidget(
                        StringManager.mention.tr(),
                        textAlign: TextAlign.center,
                        style: context.bodyMedium
                            .colorExt(ColorManager.whiteColor),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          offset: const Offset(50, 30),
          shape: RoundedRectangleBorder(
            borderRadius: 6.radius,
          ),
          color: ColorManager.black.withValues(alpha: (0.69)),
          elevation: 2,
        );
      },
    );
  }

  Future<void> showTimeDialog(BuildContext context, bool? isAdmin) async {
    String? selectedValue;

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return AnimatedDialog(
          title: StringManager.ban.tr(),
          onTap: () {
            Methods.printLog(selectedValue.toString());
            Navigator.pop(context);
            Navigator.pop(context);
            if (selectedValue == StringManager.fiveMin.tr()) {
              di<KickoutBloc>().add(
                KickOutUser(
                  ownerId: roomData.ownerId.toString(),
                  roomId: roomData.id.toString(),
                  userId: userData.id.toString(),
                  minutes: "5",
                ),
              );
            } else if (selectedValue == StringManager.fiftyMin.tr()) {
              di<KickoutBloc>().add(
                KickOutUser(
                  ownerId: roomData.ownerId.toString(),
                  roomId: roomData.id.toString(),
                  userId: userData.id.toString(),
                  minutes: "15",
                ),
              );
            } else if (selectedValue == StringManager.thirtyMin.tr()) {
              di<KickoutBloc>().add(
                KickOutUser(
                  ownerId: roomData.ownerId.toString(),
                  roomId: roomData.id.toString(),
                  userId: userData.id.toString(),
                  minutes: "30",
                ),
              );
            } else if (selectedValue == StringManager.sixtyMin.tr()) {
              di<KickoutBloc>().add(
                KickOutUser(
                  ownerId: roomData.ownerId.toString(),
                  roomId: roomData.id.toString(),
                  userId: userData.id.toString(),
                  minutes: "60",
                ),
              );
            } else if (selectedValue == StringManager.twenyFourMin.tr()) {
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
          child: Column(
            children: [
              if (isAdmin == true)
                const TextWidget(
                  StringManager.warningRemoveAdmin,
                  textAlign: TextAlign.center,
                ),
              TimeWidget(
                onSelected: (_) => selectedValue = _,
              ),
            ],
          ),
        );
      },
    );
  }
}
