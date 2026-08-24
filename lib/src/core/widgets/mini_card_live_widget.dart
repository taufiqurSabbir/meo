import '../../features/games/games.dart';

class MiniCardLiveWidget extends StatelessWidget {
  final String image, name;
  final bool isGame;

  const MiniCardLiveWidget({
    super.key,
    required this.image,
    required this.name,
    this.isGame = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isGame == true ? 60.w : 65.w,
      child: Column(
        children: [
          ImageViewWidget(
            height: 60.h,
            width: isGame == true ? 65.w : 65.w,
            padding: context.paddingOnly(bottom: 5),
            url: image,
            shape: BoxShape.circle,
            boxFit: BoxFit.cover,
            // child: isGame == true
            //     ? null
            //     : SvgPicture.asset(
            //         AssetsManager.sound,
            //         height: 15.h,
            //         width: 15.h,
            //       ),
          ),
          // 10.hBox,
          // TextWidget(
          //   name,
          //   overflow: TextOverflow.ellipsis,
          //   maxLines: 1,
          //   style: context.bodySmall.colorExt(ColorManager.textColor),
          // ),
        ],
      ),
    );
  }
}
