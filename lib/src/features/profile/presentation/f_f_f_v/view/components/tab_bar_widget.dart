part of 'package:general/src/features/profile/presentation/f_f_f_v/view/page/f_f_f_screen.dart';

class TabBarWidget extends StatelessWidget {
  final TabController controller;

  const TabBarWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TabBar(
     
      controller: controller,
      overlayColor: WidgetStateColor.transparent,
      indicatorSize: TabBarIndicatorSize.label,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      indicatorPadding: EdgeInsets.symmetric(vertical: -2.5.h, horizontal: 5.w),
      dividerHeight: 0,
      indicatorColor: ColorManager.black,
      labelPadding: context.paddingSymmetric(horizontal: 20),
      unselectedLabelStyle: context.bodyMedium.colorExt(ColorManager.greyTextColor),
      labelStyle: context.bodyMedium.w600,
      tabs:  [
        TextWidget(
          StringManager.following.tr(),
        ),
        TextWidget(
          StringManager.followers.tr(),
        ),
        TextWidget(
          StringManager.friends.tr(),
        ),
        TextWidget(
          StringManager.visitors.tr(),
        ),
      ],
    );
  }
}
