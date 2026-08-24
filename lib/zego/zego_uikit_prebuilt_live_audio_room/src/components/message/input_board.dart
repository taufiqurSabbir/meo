// Flutter imports:

// Package imports:
import 'package:general/zego/zego_uikit/zego_uikit.dart';

// Project imports:
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/inner_text.dart';

import '../../../../../src/core/index.dart';

/// @nodoc
class ZegoLiveAudioRoomInRoomMessageInputBoard extends ModalRoute<String> {
  ZegoLiveAudioRoomInRoomMessageInputBoard({
    required this.innerText,
    this.mention,
    this.rootNavigator = false,
  }) : super();

  final ZegoUIKitPrebuiltLiveAudioRoomInnerText innerText;
  final String? mention;
  final bool rootNavigator;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 200);

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => true;

  @override
  Color get barrierColor => ZegoUIKitDefaultTheme.viewBarrierColor;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return Scaffold(
      backgroundColor: ColorManager.transparent,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.of(
                context,
                rootNavigator: rootNavigator,
              ).pop(),
              child: Container(color: ColorManager.transparent),
            ),
          ),
          ZegoInRoomMessageInput(
            mention: mention,
            placeHolder: innerText.messageEmptyToast,
            backgroundColor: ColorManager.scaffoldBackgroundColor,
            inputBackgroundColor: ColorManager.white,
            textColor: Colors.black,
            textHintColor: Colors.black.withValues(alpha: (0.5 )),
            buttonColor: ColorManager.primary,
            onSubmit: () {
              Navigator.of(
                context,
                rootNavigator: rootNavigator,
              ).pop();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      ),
      child: child,
    );
  }
}
