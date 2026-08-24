// Flutter imports:
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room_live/compnents/messages/view/message_input.dart';

/// @nodoc
class ZegoLiveRoomInRoomMessageInputBoard extends ModalRoute<String> {
  ZegoLiveRoomInRoomMessageInputBoard({
    this.mention,
    this.rootNavigator = false,
  }) : super();

  final String? mention;
  final bool rootNavigator;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 200);

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => true;

  @override
  Color get barrierColor => const Color(0xff171821).withOpacity(0.4);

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
      backgroundColor: Colors.transparent,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.of(
                context,
                rootNavigator: rootNavigator,
              ).pop(),
              child: Container(color: Colors.transparent),
            ),
          ),
          ZegoInRoomMessageInput(
            mention: mention,
            backgroundColor: Colors.white,
            inputBackgroundColor: ColorManager.white,
            textColor: Colors.black,
            textHintColor: Colors.black.withOpacity(0.5),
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
