/* import 'dart:async';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/view/component/normal_gift/gift_bottom_bar.dart';
import 'package:percent_indicator/percent_indicator.dart';

class NormalCandy extends StatefulWidget {
  final void Function(int?) sendGift;
  final bool isMoment;
  const NormalCandy({required this.sendGift, this.isMoment = false, super.key});

  @override
  NormalCandyState createState() => NormalCandyState();
}

class NormalCandyState extends State<NormalCandy>
    with TickerProviderStateMixin {
  int compo = 1;
  Timer? timer;
  Timer? timerDuration;
  late final AnimationController animationController;

  double percent = 0;

  @override
  void initState() {
    animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
    showWidget(isMoment: widget.isMoment);
    super.initState();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (compo != 0)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                    text: 'Compo X  ',
                    style: context.bodyMedium.colorExt(
                      Colors.white,
                    )),
                TextSpan(
                    text: compo.toString(),
                    style: context.bodyMedium.colorExt(ColorManager.primary)),
              ],
            ),
          ),
        SizedBox(
          width: 20.w,
        ),
        InkWell(
          onTap: () {
            setState(() {
              if (timerDuration != null) {
                timerDuration?.cancel();
              }
              showWidget(isMoment: widget.isMoment);
              percent = 0;
              compo++;
            });
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              RotationTransition(
                turns: animationController,
                child: Container(
                  width: 50.w,
                  height: 50.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage(
                        AssetsManager.coinsVip,
                      ),
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),
              CircularPercentIndicator(
                radius: 34.r,
                lineWidth: 3,
                animation: true,
                curve: Curves.ease,
                animateFromLastPercent: true,
                addAutomaticKeepAlive: true,
                percent: percent < 1 ? percent : 1,
                backgroundColor: Colors.grey,
                progressColor: ColorManager.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void showWidget({required bool isMoment}) {
    if (timer != null) {
      timer?.cancel();
    }
    timer = Timer.periodic(const Duration(milliseconds: 1), (timer) {
      setState(() {
        percent = percent + 0.0017;
      });
    });
    timerDuration = Timer(const Duration(milliseconds: 2500), () {
      setState(() {
        if (compo != 0) {
          widget.sendGift(compo);
        }
        timer?.cancel();
        percent = 0;
        compo = 0;
        GiftBottomBar.typeCandy.value = TypeCandy.non;
        if (isMoment != true) {
          Navigator.pop(context);
        }
        // Navigator.pop(context);
      });
    });

    GiftBottomBar.typeCandy.value = TypeCandy.normalCandy;
  }
}
 */


import 'dart:async';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/view/component/normal_gift/gift_bottom_bar.dart';
import 'package:percent_indicator/percent_indicator.dart';

class NormalCandy extends StatefulWidget {
  final void Function(int?) sendGift;
  final bool isMoment;
  const NormalCandy({required this.sendGift, this.isMoment = false, super.key});

  @override
  NormalCandyState createState() => NormalCandyState();
}

class NormalCandyState extends State<NormalCandy>
    with TickerProviderStateMixin {
  int compo = 1;
  Timer? timer;
  Timer? timerDuration;
  late final AnimationController animationController;

  double percent = 0;

  @override
  void initState() {
    super.initState();
    animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
    showWidget(isMoment: widget.isMoment);
  }

  @override
  void dispose() {
    _sendFinalGift();
    timer?.cancel();
    timerDuration?.cancel();
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (compo != 0)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Compo X  ',
                  style: context.bodyMedium.colorExt(Colors.white),
                ),
                TextSpan(
                  text: compo.toString(),
                  style: context.bodyMedium.colorExt(ColorManager.primary),
                ),
              ],
            ),
          ),
        SizedBox(width: 20.w),
        InkWell(
          onTap: () {
            timerDuration?.cancel();
            showWidget(isMoment: widget.isMoment);
            setState(() {
              percent = 0;
              compo++;
            });
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              RotationTransition(
                turns: animationController,
                child: Container(
                  width: 50.w,
                  height: 50.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage(AssetsManager.coinsVip),
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),
              CircularPercentIndicator(
                radius: 34.r,
                lineWidth: 3,
                animation: true,
                curve: Curves.ease,
                animateFromLastPercent: true,
                addAutomaticKeepAlive: true,
                percent: percent < 1 ? percent : 1,
                backgroundColor: Colors.grey,
                progressColor: ColorManager.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void showWidget({required bool isMoment}) {
    timer?.cancel();

    timer = Timer.periodic(const Duration(milliseconds: 16), (t) {
      if (!mounted) return;
      setState(() {
        percent = (percent + 0.01).clamp(0.0, 1.0);
      });
    });

    timerDuration = Timer(const Duration(milliseconds: 2500), () {
      _sendFinalGift(); 
      if (!isMoment && mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    });

    GiftBottomBar.typeCandy.value = TypeCandy.normalCandy;
  }

  void _sendFinalGift() {
    if (compo != 0) {
      widget.sendGift(compo); 
      compo = 0;
      percent = 0;
      GiftBottomBar.typeCandy.value = TypeCandy.non;
    }
  }
}
