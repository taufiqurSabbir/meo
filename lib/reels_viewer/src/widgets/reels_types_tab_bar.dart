

import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/md_indicator.dart';

class ReelsTypesTabBar extends StatelessWidget {
  const ReelsTypesTabBar({super.key, required this.controller});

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
              indicatorColor: ColorManager.white,
              indicatorWidth: 17.w,
              indicatorHeight: 3.h,
              radius: 20),
      indicatorPadding:
      EdgeInsets.symmetric(vertical: -2.5.h, horizontal: 7.w),
      dividerHeight: 0,
      indicatorColor: ColorManager.white,
      labelPadding: context.paddingSymmetric(horizontal: 10),
      unselectedLabelStyle:
      context.bodyMedium.colorExt(ColorManager.idGreyColor).bold.size(16),
      labelStyle: context.bodyMedium.colorExt(ColorManager.whiteColor).bold.size(16),
      tabs: [
        Text(StringManager.following.tr()),
        Text(StringManager.forYou.tr()),
      ],
    );
  }
}
