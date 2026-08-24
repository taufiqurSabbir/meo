import 'dart:async';
import 'dart:ui' as ui;

import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/view/widgets/scale_animation_for_text.dart';

class LuckGiftBannerWidget extends StatefulWidget {
  final String giftImage;
  final int giftNum;
  final String reciverName;
  final String? senderName;
  final String? senderImg;
  final int? totalWin;

  const LuckGiftBannerWidget({
    super.key,
    required this.giftImage,
    required this.giftNum,
    required this.reciverName,
    required this.totalWin,
    this.senderName,
    this.senderImg,
  });
  static late AnimationController controllerBanner;
  @override
  State<LuckGiftBannerWidget> createState() => _LuckGiftBannerWidgetState();
}

class _LuckGiftBannerWidgetState extends State<LuckGiftBannerWidget>
    with TickerProviderStateMixin {
  late Animation<Offset> _offsetAnimation;

  Timer? _hideTimer;
  int? _lastGiftNum;

  @override
  void initState() {
    super.initState();

    LuckGiftBannerWidget.controllerBanner = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _offsetAnimation = Tween(
      begin: const Offset(-650, 0),
      end: const Offset(0, 0),
    ).animate(
      CurvedAnimation(
        parent: LuckGiftBannerWidget.controllerBanner,
        curve: Curves.easeInOut,
      ),
    );

    _lastGiftNum = widget.giftNum;

    LuckGiftBannerWidget.controllerBanner.forward();

    _startHideTimer();
  }

  @override
  void didUpdateWidget(covariant LuckGiftBannerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.giftNum != oldWidget.giftNum) {
      _lastGiftNum = widget.giftNum;
      _startHideTimer();
    }
  }

  void _startHideTimer() {
    _hideTimer?.cancel();

    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && widget.giftNum == _lastGiftNum) {
        LuckGiftBannerWidget.controllerBanner.reverse();
      }
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    LuckGiftBannerWidget.controllerBanner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LuckGiftBannerWidget.controllerBanner,
      builder: (context, child) {
        return Transform.translate(
          offset: _offsetAnimation.value,
          child: Container(
            height: 50.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(40.r),
                bottomLeft: Radius.circular(40.r),
              ),
              gradient: LinearGradient(
                colors: ColorManager.luckyGiftBannerColors,
              ),
            ),
            child: Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Row(
                children: [
                  SizedBox(width: 4.w),

                  /// sender image
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: ColorManager.white,
                        width: 1.w,
                      ),
                    ),
                    child: UserImage(
                      imageSize: 35.sp,
                      boxFit: BoxFit.fill,
                      image: widget.senderImg ??
                          MyDataModel.getInstance().profile?.image ??
                          "",
                    ),
                  ),

                  SizedBox(width: 5.w),

                  /// sender → receiver
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.senderName ??
                            MyDataModel.getInstance().name ??
                            "",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        children: [
                          const TextWidget("➡️"),
                          SizedBox(width: 5.w),
                          Text(
                            widget.reciverName == "الغرفة"
                                ? StringManager.allSeats.tr()
                                : widget.reciverName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 3.h),
                    ],
                  ),

                  SizedBox(width: 5.w),

                  /// Gift Image
                  UserImage(
                    image: widget.giftImage,
                    boxFit: BoxFit.fill,
                    imageSize: 40.sp,
                  ),

                  SizedBox(width: 30.w),

                  /// xN + total win
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextScaleAnimation(
                        text: "x${widget.giftNum}",
                      ),
                      if (widget.totalWin != null && widget.totalWin! > 0)
                        SizedBox(height: 5.h),
                      if (widget.totalWin != null && widget.totalWin! > 0)
                        Text(
                          "+${widget.totalWin}",
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontFamily: "BungeeSpice",
                          ),
                        ),
                    ],
                  ),

                  SizedBox(width: 20.w),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
