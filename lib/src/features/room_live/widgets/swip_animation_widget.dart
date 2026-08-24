import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

class SwipeAnimated extends StatelessWidget {
  final Widget child;
  const SwipeAnimated({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MainController.controller!,
      builder: (context, _) {
        return Opacity(
          opacity: MainController.controller?.value ?? 0.0,
          child: Transform.translate(
            offset: Offset(
              200 * (1 - (MainController.controller?.value ?? 0.0)),
              0,
            ),
            child: child,
          ),
        );
      },
    );
  }
}
