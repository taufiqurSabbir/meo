import 'package:general/src/core/index.dart';

class LuckyBoxWinnerView extends StatelessWidget {
  final String name, coins;
  const LuckyBoxWinnerView({
    super.key,
    required this.name,
    required this.coins,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: context.paddingOnly(
        top: 10.h,
        bottom: 10.h,
        end: 15.w,
        start: 15.w,
      ),
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            "assets/images/win-bubble.png",
          ),
          fit: BoxFit.fill,
        ),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: name,
              style: context.bodyMedium
                  .size(13)
                  .copyWith(fontWeight: FontWeight.bold)
                  .colorExt(ColorManager.white),
            ),
            TextSpan(
              text: " ${StringManager.win.tr()} ",
              style: context.bodyMedium.size(13).colorExt(ColorManager.white),
            ),
            TextSpan(
              text: coins,
              style: const TextStyle(
                fontFamily: "BungeeSpice",
              ),
            ),
            TextSpan(
              text: StringManager.coinsInLuckyBag.tr(),
              style: context.bodyMedium.size(13).colorExt(ColorManager.white),
            ),
          ],
        ),
      ),
    );
  }
}
