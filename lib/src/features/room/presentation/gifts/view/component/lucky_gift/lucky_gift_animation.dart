import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/controller/lucky_gift_controller.dart';

class LuckyGiftSeatAnimation extends StatefulWidget {
  final String? img;
  final double? left;
  final double? right;
  final List<SeatPosition> seatPosition;
  final int numberOfCircles;

  const LuckyGiftSeatAnimation({
    super.key,
    this.img = "",
    this.left,
    this.right,
    required this.seatPosition,
    required this.numberOfCircles,
  });

  @override
  LuckyGiftSeatAnimationState createState() => LuckyGiftSeatAnimationState();
}

class LuckyGiftSeatAnimationState extends State<LuckyGiftSeatAnimation>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _moveController;

  final Duration bounceDuration = const Duration(milliseconds: 600);
  final Duration moveDuration = const Duration(seconds: 2);

  final List<Animation<Offset>> _animations = [];
  final List<Animation<double>> _sizeAnimations = [];
  final List<Animation<double>> _opacityAnimations = [];

  late Animation<double> _bounceScale;
  bool _isBounceCompleted = false;
  ValueNotifier<int> luckyGiftAnimationWidgetsRebuild = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      duration: bounceDuration,
      vsync: this,
    );

    _bounceScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );

    _moveController = AnimationController(
      duration: moveDuration,
      vsync: this,
    );

    for (int i = 0; i < widget.numberOfCircles; ++i) {
      final double endX = widget.seatPosition[i].x;
      final double endY = widget.seatPosition[i].y;

      _animations.add(
        Tween<Offset>(
          begin: Offset(
            ScreenUtil().screenWidth / 3,
            ScreenUtil().screenHeight / 3,
          ),
          end: Offset(endX, endY),
        ).animate(
          CurvedAnimation(
            parent: _moveController,
            curve: Curves.easeOut,
          ),
        ),
      );

      _sizeAnimations.add(
        Tween<double>(begin: 130.h, end: 30.h).animate(
          CurvedAnimation(parent: _moveController, curve: Curves.easeOut),
        ),
      );

      _opacityAnimations.add(
        Tween<double>(begin: 1.0, end: 0.0).animate(
          CurvedAnimation(
            parent: _moveController,
            curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
          ),
        ),
      );
    }

    _bounceController.forward().whenComplete(() {
      setState(() {
        _isBounceCompleted = true;
      });
      _moveController.forward().whenComplete(() {
        luckyGiftAnimationWidgetsRebuild.value++;
      });
    });
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _moveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: luckyGiftAnimationWidgetsRebuild,
      builder: (context, show, _) {
        if (show == 0) {
          return Stack(
            alignment: Alignment.bottomLeft,
            children: [
              if (!_isBounceCompleted)
                Center(
                  child: ScaleTransition(
                    scale: _bounceScale,
                    child: widget.img == ""
                        ? const CircleAvatar(
                            backgroundColor: Colors.yellow,
                            radius: 90,
                          )
                        : ImageViewWidget(
                            width: 130.w,
                            height: 130.h,
                            radius: 90.r,
                            url: widget.img ?? "",
                            isFromRoom: true,
                            isGift: true,
                          ),
                  ),
                ),
              if (_isBounceCompleted)
                ...List.generate(widget.numberOfCircles, (index) {
                  return AnimatedBuilder(
                    animation: _moveController,
                    builder: (context, child) {
                      final animationValue = _animations[index].value;
                      final size = _sizeAnimations[index].value;
                      final opacity = _opacityAnimations[index].value;

                      final left = animationValue.dx;
                      final top = animationValue.dy;

                      return Positioned(
                        left: left * 1.05,
                        top: top * 1.05,
                        child: Opacity(
                          opacity: opacity,
                          child: widget.img == ""
                              ? const CircleAvatar(
                                  backgroundColor: Colors.yellow,
                                  radius: 23.0,
                                )
                              : ImageViewWidget(
                                  width: size,
                                  height: size,
                                  radius: 50.r,
                                  url: widget.img ?? "",
                                  isFromRoom: true,
                                  isGift: true,
                                ),
                        ),
                      );
                    },
                  );
                }),
            ],
          );
        } else {
          return const SizedBox();
        }
      },
    );
  }
}
