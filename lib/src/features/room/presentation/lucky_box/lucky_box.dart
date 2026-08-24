import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room/presentation/lucky_box/component/lucky_box_content.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

class LuckyBox extends StatelessWidget {
  final EnterRoomModel roomData;
  const LuckyBox({required this.roomData, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LuckyBoxBloc, LuckyBoxState>(
      bloc: di<LuckyBoxBloc>(),
      listener: (context, state) {
        if (state.sendLuckyBoxReqState?.isLoading == true) {
          Methods.showToast(
            context,
            isLoading: true,
          );
        }
        if (state.sendLuckyBoxReqState?.isLoaded == true) {
          if (MainController.streamType.value == "audio") {
            ZegoUIKit.instance.sendInRoomMessage(
              ZegoInRoomMessage.jsonBody(
                message: StringManager.sendBoxMessageKey,
                attributes: {
                  "coins": state.sendLuckyBoxEntity?.coins.toString() ?? "",
                  "id": state.sendLuckyBoxEntity?.id.toString() ?? "",
                  "name": state.sendLuckyBoxEntity?.user.name ?? "",
                  "image": state.sendLuckyBoxEntity?.user.image ?? "",
                  "uuid": state.sendLuckyBoxEntity?.user.uuid ?? "",
                  "usersNumber": state.sendLuckyBoxEntity?.usersNum ?? "",
                  "ownerId": state.sendLuckyBoxEntity?.user.id.toString() ?? "",
                  "roomId": RoomData.instance.room.id.toString(),
                  "remTime": state.sendLuckyBoxEntity?.endTime.toString() ?? "",
                  "box_type":
                      state.sendLuckyBoxEntity?.type.toLowerCase() == "super"
                          ? "super"
                          : "normal",
                  'type': 'games'
                },
              ),
            );
          } else {
            MainController().sendMessage(
              StringManager.sendBoxMessageKey,
              'luckyBox',
              data: {
                "coins": state.sendLuckyBoxEntity?.coins.toString() ?? "",
                "id": state.sendLuckyBoxEntity?.id.toString() ?? "",
                "name": state.sendLuckyBoxEntity?.user.name ?? "",
                "image": state.sendLuckyBoxEntity?.user.image ?? "",
                "uuid": state.sendLuckyBoxEntity?.user.uuid ?? "",
                "usersNumber": state.sendLuckyBoxEntity?.usersNum ?? "",
                "ownerId": state.sendLuckyBoxEntity?.user.id.toString() ?? "",
                "roomId": RoomData.instance.room.id.toString(),
                "remTime": state.sendLuckyBoxEntity?.endTime.toString() ?? "",
                "box_type":
                    state.sendLuckyBoxEntity?.type.toLowerCase() == "super"
                        ? "super"
                        : "normal",
                'type': 'games'
              },
            );
          }

          di<LuckyBoxBloc>().add(ResetPickupLuckyBoxEvent());
          Navigator.pop(context);
        }
        if (state.sendLuckyBoxReqState?.isError == true) {
          Methods.showToast(
            context,
            isError: true,
            message: state.message ?? '',
          );
        }
      },
      builder: (context, state) {
        return HandlingDataWidget(
          reqState: state.getLuckyBoxReqState ?? RequestState.idle,
          title: '',
          subTitle: '',
          needLoadingWidget: false,
          child: Container(
            height: ScreenUtil().screenHeight / 1.85,
            width: ScreenUtil().screenWidth,
            color: ColorManager.transparent,
            child: LuckyBoxContent(
              luckyBoxEntity: state.boxData,
              room: roomData,
            ),
          ),
        );
      },
    );
  }
}
