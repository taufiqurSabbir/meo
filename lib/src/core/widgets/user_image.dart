import 'package:general/src/core/index.dart';

class UserImage extends StatelessWidget {
  final double? imageSize;
  final double? frameSize;
  final double? positionedTop;
  final double? positionedBottom;
  final double? positionedLeft;
  final double? positionedRight;
  final double? imageWidth;
  final double? imageHeight;
  final String image;
  final String? frame;
  final String? uniquId;
  final BoxFit? boxFit;
  final Widget? child;
  final BoxBorder? border;
  final bool? isAsset;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? margin;
  // final bool isNotCache;

  const UserImage({
    this.child,
    this.imageHeight,
    this.imageWidth,
    required this.image,
    this.boxFit,
    this.imageSize,
    this.border,
    this.borderRadius,
    this.frameSize,
    this.frame,
    this.isAsset,
    this.margin,
    this.uniquId,
    this.positionedTop,
    this.positionedBottom,
    this.positionedLeft,
    this.positionedRight,
    // this.isNotCache = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          width: imageSize,
          height: imageSize,
          decoration: BoxDecoration(
            border:
                border ?? Border.all(color: ColorManager.transparent, width: 0),
            borderRadius: borderRadius ??
                BorderRadius.circular((frameSize ?? imageSize ?? 70.w) / 2),
          ),
          child: ClipRRect(
            borderRadius:
                borderRadius ?? ((frameSize ?? imageSize ?? 70.w) / 2).radius,
            child: SizedBox(
              width: imageSize,
              height: imageSize,
              child: image.isNotEmpty && image != ""
                  ? ImageViewWidget(
                      url: image,
                      boxFit: boxFit ?? BoxFit.cover,
                      width: imageWidth ?? imageSize ?? 60.w,
                      height: imageHeight ?? imageSize ?? 60.w,
                    )
                  : Image.asset(
                      AssetsManager.logo,
                      width: imageWidth ?? imageSize ?? 60.w,
                      height: imageHeight ?? imageSize ?? 60.w,
                    ),
            ),
          ),
        ),
        if (frame != null && frame != '')
          isAsset == true
              ? (frame!.contains("svg")
                  ? Positioned.fill(
                      child: SvgPicture.asset(
                        frame ?? "",
                        width: frameSize ?? 70.w,
                        height: frameSize ?? 70.w,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Positioned.fill(
                      child: Image.asset(
                        frame ?? "",
                        width: frameSize ?? 70.w,
                        height: frameSize ?? 70.w,
                      ),
                    ))
              : ((frame?.contains(".svga") == true) ||
                      (frame?.contains(".zz") == true))
                  ? Positioned(
                      child: CacheSvgaWidget(
                        url: frame ?? '',
                        width: frameSize ?? 70.w,
                        height: frameSize ?? 70.w,
                        boxFit: BoxFit.cover,
                        isStopErrorAndLoadingFrame: false,
                      ),
                    )
                  : Positioned(
                      child: ImageViewWidget(
                        url: frame ?? "",
                        boxFit: boxFit ?? BoxFit.cover,
                        width: frameSize ?? 70.w,
                        height: frameSize ?? 70.w,
                        isStopLoadingAndError: false,
                      ),
                    ),
        child ?? const SizedBox(),
      ],
    );
  }
}
