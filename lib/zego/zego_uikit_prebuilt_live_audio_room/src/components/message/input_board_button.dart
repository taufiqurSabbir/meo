// Package imports:

import 'package:general/src/features/room/presentation/room_controller.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/message/input_board.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/inner_text.dart';

import '../../../../../src/core/index.dart';

/// @nodoc
class ZegoLiveAudioRoomInRoomMessageInputBoardButton extends StatefulWidget {
  final Size? iconSize;
  final Size? buttonSize;
  final ZegoUIKitPrebuiltLiveAudioRoomInnerText innerText;
  final bool rootNavigator;

  final Function(int)? onSheetPopUp;
  final Function(int)? onSheetPop;

  const ZegoLiveAudioRoomInRoomMessageInputBoardButton({
    super.key,
    required this.innerText,
    this.rootNavigator = false,
    this.iconSize,
    this.buttonSize,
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
        if (HomePage.isConnectToInternet == true) {
          if (RoomData.instance.isLockedComments == true) {
            Methods.showToast(context,
                isError: true, message: StringManager.commentsLocked);
          } else {
            final key = DateTime.now().millisecondsSinceEpoch;
            widget.onSheetPopUp?.call(key);

            Navigator.of(
              context,
              rootNavigator: widget.rootNavigator,
            )
                .push(
              ZegoLiveAudioRoomInRoomMessageInputBoard(
                innerText: widget.innerText,
                rootNavigator: widget.rootNavigator,
              ),
            )
                .then((value) {
              widget.onSheetPop?.call(key);
            });
          }
        } else {
          Methods.showToast(
            context,
            message: StringManager.pleaseCheckInternet.tr(),
            isError: true,
          );
        }
      },
      child: Container(
        height: 35.h,
        width: 110.w,
        decoration: BoxDecoration(
          color: ColorManager.white.withValues(alpha: (0.1)),
          borderRadius: 20.radius,
        ),
        padding: context.paddingOnly(start: 20.h, top: 7),
        child: TextWidget(
          StringManager.sayHi.tr(),
          style: TextStyle(
            color: ColorManager.whiteColor,
            fontSize: 14.sp,
          ),
        ),
      ),
    );
  }
}
