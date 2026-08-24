part of 'package:general/src/features/moment/presentation/view/moment_page.dart';

class _MomentTypesTabBar extends StatelessWidget {
  const _MomentTypesTabBar({required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: controller,
      overlayColor: WidgetStateColor.transparent,
      indicatorSize: TabBarIndicatorSize.label,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      indicator: MDIndicator(
          indicatorColor: ColorManager.headerColor,
          indicatorWidth: 17.w,
          indicatorHeight: 4.h,
          radius: 20),
      indicatorPadding: EdgeInsets.symmetric(vertical: -2.5.h, horizontal: 7.w),
      dividerHeight: 0,
      indicatorColor: ColorManager.headerColor,
      labelPadding: context.paddingSymmetric(horizontal: 10),
      unselectedLabelStyle: context.bodyMedium
          .colorExt(ColorManager.headerColor.withOpacity(0.5))
          .size(14),
      labelStyle:
          context.bodyMedium.w600.size(14).colorExt(ColorManager.headerColor),
      tabs: [
        Text(StringManager.follow.tr()),
        Text(StringManager.recommend.tr()),
        Text(StringManager.latest.tr()),
      ],
    );
  }
}
