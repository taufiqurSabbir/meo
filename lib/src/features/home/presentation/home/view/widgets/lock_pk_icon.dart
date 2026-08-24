import '../../../../../../core/index.dart';

class LockAndPkIcon extends StatelessWidget {
  final bool isPK, passwordStatus, hasLuckyBox;

  const LockAndPkIcon({
    super.key,
    required this.passwordStatus,
    required this.isPK,
    required this.hasLuckyBox,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isPK) ...[
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [
                ColorManager.white,
                ColorManager.white,
                ColorManager.white.withValues(alpha: (0.685)),
                ColorManager.white.withValues(alpha: (0.15)),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ).createShader(bounds),
            child: Container(
              decoration: const BoxDecoration(
                color: ColorManager.white,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: context.paddingAll(5),
                child: Image.asset(
                  AssetsManager.pkIcon,
                  color: ColorManager.primary,
                  height: 20.h,
                  width: 20.w,
                ),
              ),
            ),
          ),
          5.wBox,
        ],
        if (passwordStatus) ...[
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [
                ColorManager.white,
                ColorManager.white,
                ColorManager.white.withValues(alpha: (0.685)),
                ColorManager.white.withValues(alpha: (0.15)),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ).createShader(bounds),
            child: Container(
              decoration: const BoxDecoration(
                color: ColorManager.white,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: context.paddingAll(5),
                child: Image.asset(
                  AssetsManager.lockRoomIcon,
                  color: ColorManager.primary,
                  height: 20.h,
                  width: 20.w,
                ),
              ),
            ),
          ),
          5.wBox,
        ],
        if (hasLuckyBox /* && ConstantsManager.isShowLuckyBox */)
          Image.asset(
            AssetsManager.luckyBox,
            width: 30.h,
            height: 30.h,
          ),
      ],
    );
  }
}
