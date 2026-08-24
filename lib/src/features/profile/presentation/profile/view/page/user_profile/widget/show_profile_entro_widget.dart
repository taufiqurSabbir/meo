part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';

class ShowProfileEntroWidget extends StatelessWidget {
  final String userIntroUrl;
  final String userIntType;

  const ShowProfileEntroWidget({
    super.key,
    required this.userIntroUrl,
    required this.userIntType,
  });

  @override
  Widget build(BuildContext context) {
    switch (userIntType) {
      case 'svga':
      case 'zz':
      case 'zzz':
        return CacheSvgaWidget(
          url: EndPoints.getImage(userIntroUrl),
          height: ScreenUtil().screenHeight,
          width: ScreenUtil().screenWidth,
          boxFit: BoxFit.fill,
          isShowGift: true,
        );
      case 'vap':
        return CachedVapWidget(
          height: ScreenUtil().screenHeight,
          width: ScreenUtil().screenWidth,
          url: EndPoints.getImage(userIntroUrl),
        );
      case 'mp4':
        return CacheVideoWidget(
          videoUrl: EndPoints.getImage(userIntroUrl),
          height: ScreenUtil().screenHeight,
          width: ScreenUtil().screenWidth,
          isShowGift: true,
        );
      case 'alpha':
        return CacheAlphaWidget(
          url: EndPoints.getImage(userIntroUrl),
          width: ScreenUtil().screenWidth,
          height: ScreenUtil().screenHeight,
        );

      default:
        return ImageViewWidget(
          url: EndPoints.getImage(userIntroUrl),
          height: ScreenUtil().screenHeight,
          width: ScreenUtil().screenWidth,
          boxFit: BoxFit.fill,
          radius: 10,
        );
    }
  }
}
