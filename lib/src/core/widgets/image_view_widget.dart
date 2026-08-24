import 'package:general/src/core/index.dart';

class ImageViewWidget extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final double? maxHeight;
  final double? widthLoading;
  final double? heightLoading;
  final double? widthError;
  final double? heightError;
  final double? radius;
  final double? scale;
  final BoxFit? boxFit;
  final BoxShape? shape;
  final Widget? child;
  final EdgeInsetsDirectional? padding;
  final EdgeInsetsDirectional? margin;
  final Border? border;
  final bool? isFromRoom;
  final bool? isCp;
  final bool? isBubble;
  final bool? isRoomProfile;
  final bool isStopLoadingAndError;
  final bool isStopForProfileRoom;
  final void Function()? detectError;
  final bool? isGift;

  const ImageViewWidget({
    required this.url,
    super.key,
    this.height,
    this.width,
    this.padding,
    this.shape,
    this.boxFit,
    this.margin,
    this.border,
    this.child,
    this.radius,
    this.isFromRoom,
    this.widthError,
    this.heightError,
    this.isCp,
    this.isBubble = false,
    this.isRoomProfile = false,
    this.heightLoading,
    this.scale,
    this.maxHeight,
    this.widthLoading,
    this.detectError,
    this.isStopLoadingAndError = true,
    this.isStopForProfileRoom = false,
    this.isGift = false,
  });

  @override
  Widget build(BuildContext context) {
    final isSvg = url.toLowerCase().endsWith('.svg');

    return isSvg
        ? CacheSvgWidget(
            url: url,
            height: height,
            width: width,
            padding: padding,
            shape: shape,
            boxFit: boxFit,
            margin: margin,
            border: border,
            radius: radius,
            isFromRoom: isFromRoom,
            widthError: widthError,
            heightError: heightError,
            isCp: isCp,
            isBubble: isBubble,
            isRoomProfile: isRoomProfile,
            heightLoading: heightLoading,
            scale: scale,
            maxHeight: maxHeight,
            widthLoading: widthLoading,
            detectError: detectError,
            isStopLoadingAndError: isStopLoadingAndError,
            isStopForProfileRoom: isStopForProfileRoom,
            isGift: isGift,
            child: child,
          )
        : CacheImageWidget(
            url: url,
            height: height,
            width: width,
            padding: padding,
            shape: shape,
            boxFit: boxFit,
            margin: margin,
            border: border,
            radius: radius,
            isFromRoom: isFromRoom,
            widthError: widthError,
            heightError: heightError,
            isCp: isCp,
            isBubble: isBubble,
            isRoomProfile: isRoomProfile,
            heightLoading: heightLoading,
            scale: scale,
            maxHeight: maxHeight,
            widthLoading: widthLoading,
            detectError: detectError,
            isStopLoadingAndError: isStopLoadingAndError,
            isStopForProfileRoom: isStopForProfileRoom,
            isGift: isGift,
            child: child,
          );
  }
}
