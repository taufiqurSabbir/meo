import 'package:general/src/core/index.dart';

class BackgroundImgWidget extends StatelessWidget {
  final Widget child;
  final String? img;
  final bool? resize;
  final double? bottom;

  const BackgroundImgWidget({
    required this.child,
    this.bottom,
    this.img,
    super.key,
    this.resize,
  });

  @override
  Widget build(BuildContext context) {
    final background = HiveManager().getData(
          KeysManager.USER_BOX,
          KeysManager.BACKGROUND_KEY,
        ) ??
        "";
    final backgroundType = HiveManager().getData(
          KeysManager.USER_BOX,
          KeysManager.BACKGROUND_TYPE_KEY,
        ) ??
        "";

    Widget backgroundWidget;
    Methods.printLog("Background: $background, Type: $backgroundType");
    if (background != null && background != "" && !_isColor(background)) {
      backgroundWidget = ShaderMask(
        shaderCallback: (bounds) {
          return LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ColorManager.black,
              ColorManager.black.withOpacity(0.7),
              ColorManager.black.withOpacity(0.3),
              ColorManager.transparent,
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ).createShader(bounds);
        },
        blendMode: BlendMode.dstIn,
        child: ImageViewWidget(
          url: background,
          height: 220.h,
          width: ScreenUtil().screenWidth,
          boxFit: BoxFit.cover,
        ),
      );
    } else if (background != null && background != "" && _isColor(background)) {
      backgroundWidget = Container(
        height: 220.h,
        decoration: BoxDecoration(
          gradient:
              GradientHelper.buildGradientFromHeaderColor(ColorManager.primary),
        ),
      );
    } else {
      backgroundWidget = Container(
        height: 220.h,
        decoration: BoxDecoration(
          gradient:
              GradientHelper.buildGradientFromHeaderColor(ColorManager.primary),
        ),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: resize ?? true,
      backgroundColor: ColorManager.white,
      body: Stack(
        children: [
          SizedBox(
            height: 220.h,
            width: ScreenUtil().screenWidth,
            child: backgroundWidget,
          ),
          child,
        ],
      ),
    );
  }

  bool _isColor(String value) {
    return RegExp(r'^#?([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$').hasMatch(value);
  }
}

class GradientHelper {
  static LinearGradient buildGradientFromHeaderColor(Color baseColor) {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        baseColor,
        _lighten(baseColor, 0.3),
        _lighten(baseColor, 0.6),
        ColorManager.white,
      ],
      stops: const [0.0, 0.3, 0.7, 1.0],
    );
  }

  static LinearGradient buildGradientFromBottomColor(Color baseColor) {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        ColorManager.white,
        _lighten(baseColor, 0.4),
        _lighten(baseColor, 0.3),
        baseColor,
      ],
      stops: const [0.0, 0.6, 1.0, 1.0],
    );
  }

  static LinearGradient buildGradientFromRightColor(Color baseColor) {
    return LinearGradient(
      colors: [
        ColorManager.primary,
        ColorManager.primary.withValues(alpha: (0.7)),
        ColorManager.whiteColor
      ],
      stops: const [
        0.0,
        0.6,
        1.0,
      ],
    );
  }

  static Color _lighten(Color color, double amount) {
    assert(amount >= 0 && amount <= 1);

    final hsl = HSLColor.fromColor(color);
    final hslLight = hsl.withLightness(
      (hsl.lightness + amount).clamp(0.0, 1.0),
    );
    return hslLight.toColor();
  }
}
