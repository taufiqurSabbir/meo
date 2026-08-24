import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/domain/entities/user_entity.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/add_or_delete_block/add_or_delete_block_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/add_or_delete_block/add_or_delete_block_event.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';
import 'package:general/src/features/room/data/model/enter_room_model.dart';
import 'package:general/src/features/room/presentation/component/profile/widgets/time_widget.dart';
import 'package:general/src/features/room/presentation/manager/kickout_manger/kickout_bloc.dart';
import 'package:general/src/features/room/presentation/manager/kickout_manger/kickout_events.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/message/input_board.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

class SettingProfileRoomDropDown extends StatelessWidget {
  const SettingProfileRoomDropDown({
    super.key,
    required this.userData,
    required this.roomData,
  });

  final UserEntity userData;
  final EnterRoomModel roomData;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () {
            String name = userData.name?.replaceAll(" ", "_") ?? "";
            Navigator.pop(context);
            Navigator.of(context).push(
              ZegoLiveAudioRoomInRoomMessageInputBoard(
                mention: "@$name",
                innerText: ZegoUIKitPrebuiltLiveAudioRoomInnerText(),
              ),
            );
          },
          child: Text("@",
              style: context.bodyMedium.size(18).colorExt(
                    ColorManager.primary,
                  )),
        ),
        10.wBox,
        InkWell(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topRight: 20.radiusCircular,
                  topLeft: 20.radiusCircular,
                ),
              ),
              builder: (_) {
                return ReportDialogForUsers(userId: '${userData.id}');
              },
            );
          },
        ),
        10.wBox,
        InkWell(
          onTap: () {
            showTimeDialog(context);
          },
          child: Icon(
            Icons.block,
            color: ColorManager.primary,
            weight: 16.h,
          ),
        ),
      ],
    );
  }

  void onChange({
    required String value,
    required BuildContext context,
    required UserEntity userData,
    required EnterRoomModel roomData,
  }) {
    if (value == StringManager.report.tr()) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          topLeft: Radius.circular(20),
        )),
        builder: (_) {
          return ReportDialogForUsers(
            userId: userData.id.toString(),
          );
        },
      );
    } else if (value == StringManager.block.tr()) {
      showTimeDialog(context);
    } else if (value == StringManager.ban.tr()) {
      showDialog<String>(
        context: context,
        builder: (BuildContext _) => AlertDialog(
          title: Text(StringManager.warning.tr()),
          content: Text(StringManager.areYouSureBlock.tr()),
          actions: <Widget>[
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, StringManager.cancel.tr()),
              child: Text(StringManager.cancel.tr()),
            ),
            TextButton(
              onPressed: () {
                di<AddOrRemoveBlock>().add(
                  AddBlockListEvent(
                    userId: userData.id.toString(),
                    context,
                  ),
                );
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text(StringManager.confirm.tr()),
            ),
          ],
        ),
      );
    }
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
