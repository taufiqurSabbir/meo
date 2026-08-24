import 'package:general/src/core/index.dart';
import 'package:general/src/features/room_live/compnents/messages/view/input_board.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

/// @nodoc
class ZegoLiveAudioRoomInRoomMessageInputBoardButton extends StatefulWidget {
  final bool rootNavigator;
  final Function(int)? onSheetPopUp;
  final Function(int)? onSheetPop;

  const ZegoLiveAudioRoomInRoomMessageInputBoardButton({
    super.key,
    this.rootNavigator = false,
    this.onSheetPopUp,
    this.onSheetPop,
  });

  @override
  State<ZegoLiveAudioRoomInRoomMessageInputBoardButton> createState() =>
      _ZegoLiveAudioRoomInRoomMessageInputBoardButtonState();
}

/// @nodoc
class _ZegoLiveAudioRoomInRoomMessageInputBoardButtonState
    extends State<ZegoLiveAudioRoomInRoomMessageInputBoardButton> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (MainController.commentsDisabled.value) {
          if (MainController.isHost) {
            Methods.showToast(
              context,
              isError: true,
              message: StringManager.youDisabledTheComments.tr(),
            );
          } else {
            Methods.showToast(
              context,
              isError: true,
              message: StringManager.hostDisabledTheComments.tr(),
            );
          }
        } else {
          final key = DateTime.now().millisecondsSinceEpoch;
          widget.onSheetPopUp?.call(key);

          Navigator.of(
            context,
            rootNavigator: widget.rootNavigator,
          )
              .push(
            ZegoLiveRoomInRoomMessageInputBoard(
              rootNavigator: widget.rootNavigator,
            ),
          )
              .then((value) {
            widget.onSheetPop?.call(key);
          });
        }
      },
      child: Container(
        padding: context.paddingOnly(start: 5),
        decoration: BoxDecoration(
          color: ColorManager.white.withOpacity(0.2),
          borderRadius: 20.radius,
        ),
        width: ScreenUtil().screenWidth * 0.3,
        height: 30,
        child: Row(
          children: [
            15.wBox,
            TextWidget(
              StringManager.sendMessage.tr(),
              style: context.bodySmall.colorExt(ColorManager.whiteColor),
            ),
          ],
        ),
      ),
    );
  }
}
