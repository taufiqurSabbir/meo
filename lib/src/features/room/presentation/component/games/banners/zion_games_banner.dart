import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';

class ZionGamesBanner extends StatefulWidget {
  const ZionGamesBanner({
    super.key,
    required this.userImage,
    required this.username,
    required this.coins,
    required this.gameImage,
    required this.speed,
  });
  final String userImage, username, coins, gameImage, speed;

  @override
  State<ZionGamesBanner> createState() => _ZionGamesBannerState();
}

class _ZionGamesBannerState extends State<ZionGamesBanner>
    with TickerProviderStateMixin {
  late AnimationController bannerController;
  late Animation<Offset> offsetAnimationBanner;
  late SVGAAnimationController animationController;

  void loadAnimation() async {
    final videoItem =
        await SVGAParser.shared.decodeFromAssets(AssetsManager.zionGamesBanner);

    animationController.videoItem = videoItem;

    animationController.forward().whenComplete(() {
      animationController.clear();
    });
  }

  @override
  void initState() {
    super.initState();
    animationController = SVGAAnimationController(vsync: this);
    loadAnimation();

    if (widget.speed == "normal") {
      bannerController = AnimationController(
        duration: const Duration(seconds: 4), // 2s in, 1s stay, 2s out
        vsync: this,
      );
    } else {
      bannerController = AnimationController(
        duration: const Duration(seconds: 2), // 2s in, 1s stay, 2s out
        vsync: this,
      );
    }

    offsetAnimationBanner = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(1.0, 0.0), // off-screen right
          end: const Offset(0.0, 0.0), // center
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
      TweenSequenceItem(
        tween: ConstantTween<Offset>(
          const Offset(0.0, 0.0), // pause at center
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(0.0, 0.0),
          end: const Offset(-1.0, 0.0), // off-screen left
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
    ]).animate(bannerController);

    bannerController.forward().whenComplete(
      () {
        //animationController.clear();
        di<FetchUserDataBloc>().add(const ShowBannerInAppEvent(bannerData: {}));
        if (GiftController().userBannerData.isNotEmpty) {
          GiftController().userBannerData.removeAt(0);
          if (GiftController().userBannerData.isEmpty) {
            di<FetchUserDataBloc>()
                .add(const ShowBannerInAppEvent(bannerData: {}));
          } else {
            Future.delayed(
              const Duration(milliseconds: 300),
              () {
                GiftController().showNextBanner();
              },
            );
          }
        }
      },
    );
  }

  @override
  void dispose() {
    bannerController.dispose();
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: bannerController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            offsetAnimationBanner.value.dx * MediaQuery.of(context).size.width,
            offsetAnimationBanner.value.dy,
          ),
          child: SizedBox(
            height: 70.h,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                SVGAImage(
                  animationController,
                  fit: BoxFit.cover,
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: 80.w,
                    right: 80.w,
                    top: 25.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      UserImage(
                        borderRadius: BorderRadius.circular(5),
                        imageSize: 35.sp,
                        boxFit: BoxFit.fill,
                        image: widget.gameImage,
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            widget.username,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            widget.coins,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          SizedBox(height: 2.h),
                        ],
                      ),
                      UserImage(
                        borderRadius: BorderRadius.circular(100),
                        imageSize: 35.sp,
                        boxFit: BoxFit.fill,
                        image: widget.userImage,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
