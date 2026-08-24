import '../../../../../core/index.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.offWhite,
      appBar: AppBarWidget(
        backgroundColor: ColorManager.offWhite,
        title: StringManager.aboutUs.tr(),
      ),
      body: Container(
        width: ScreenUtil().screenWidth,
        height: ScreenUtil().screenHeight,
        padding: context.paddingSymmetric(horizontal: 20),
        child: Column(
          children: [
            25.hBox,
            Image.asset(
              AssetsManager.logo,
              scale: 5,
            ),
            15.hBox,
            TextWidget(
              StringManager.appName.tr(),
              style:
                  context.bodyMedium.size(25).colorExt(ColorManager.blackColor),
            ),
            15.hBox,
            const TextWidget(
              StringManager.versionAppName
            )
          ],
        ),
      ),
    );
  }
}
