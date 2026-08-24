import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/show_svga.dart';

class VisitorsCount extends StatelessWidget {
  final String count;
  final double? fontSize;
  final FontWeight? fontWeight;
  final double? iconSize;
  final bool isList;
  final bool isTop;
  final Color? color;
  const VisitorsCount({
    super.key,
    required this.count,
    this.fontSize,
    this.fontWeight,
    this.iconSize,
    this.color,
    this.isList = false,
    this.isTop = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isList) {
      return _buildListView();
    } else if (isTop) {
      return _buildWhiteIconView(context);
    } else {
      return _buildDefaultView(context);
    }
  }

  Widget _buildListView() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ShowSVGA(
          svgaAssetPath: AssetsManager.visitorCounterBlack,
          height: 19.h,
          width: 19.h,
        ),
        TextWidget(
          count,
          style: TextStyle(
            color: color ?? ColorManager.blackColor,
            fontSize: fontSize ?? 10,
            fontWeight: fontWeight ?? FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultView(BuildContext context) {
    return Padding(
      padding: context.paddingSymmetric(horizontal: 5, vertical: 1),
      child: Row(
        children: [
          ShowSVGA(
            svgaAssetPath: AssetsManager.visitorIcon,
            height: 20.h,
            width: 19.h,
          ),
          TextWidget(count,
              style: context.bodyMedium
                  .size(fontSize ?? 9)
                  .colorExt(color ?? ColorManager.blackColor)
                  .copyWith(
                    fontWeight: fontWeight ?? FontWeight.w400,
                  ))
        ],
      ),
    );
  }

  Widget _buildWhiteIconView(BuildContext context) {
    return Padding(
      padding: context.paddingSymmetric(horizontal: 5, vertical: 1),
      child: Row(
        children: [
          ShowSVGA(
            svgaAssetPath: AssetsManager.visitorCounterWhite,
            height: 23.h,
            width: 25.h,
          ),
          TextWidget(
            count,
            style: context.bodyMedium
                .colorExt(ColorManager.whiteColor)
                .size(fontSize ?? 12)
                .copyWith(fontWeight: fontWeight ?? FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
