part of 'package:general/src/features/moment/presentation/view/moment_page.dart';

class _MomentTabBar extends StatelessWidget {
  const _MomentTabBar({required this.controller});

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
      indicatorPadding:
      EdgeInsets.symmetric(vertical: -2.5.h, horizontal: 7.w),
      dividerHeight: 0,
      indicatorColor: ColorManager.black,
      labelPadding: context.paddingOnly(start: 10),
      unselectedLabelStyle:
      context.bodyMedium.colorExt(ColorManager.headerColor.withOpacity(0.7)).size(18),
      labelStyle: context.bodyMedium.w600.size(18).colorExt(ColorManager.headerColor),
      tabs: [
        Text(StringManager.moment.tr()),
        Text(StringManager.online.tr()),
      ],
    );
  }
}
