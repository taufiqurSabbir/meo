
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/md_indicator.dart';

class GiftsTabBarBody extends StatelessWidget {
  const GiftsTabBarBody({super.key, required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TabBar(
        controller: controller,
        overlayColor: WidgetStateColor.transparent,
        
        indicatorSize: TabBarIndicatorSize.label,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicator: MDIndicator(
            indicatorColor: ColorManager.lightBlack,
            indicatorWidth: 17.0.w,
            indicatorHeight: 4.h,
            radius: 20
        ),
        indicatorPadding:
            EdgeInsets.symmetric(vertical: -2.5.h, horizontal: 5.w),
        dividerHeight: 0,
        indicatorColor: ColorManager.black,
        labelPadding: context.paddingOnly(start: 10,end: 25),
        unselectedLabelStyle:
            context.bodyMedium.colorExt(ColorManager.trailingColor).size(16),
        labelStyle: context.bodyMedium.size(16).colorExt(ColorManager.blackColor),
        tabs: [
          Text(StringManager.gift.tr()),
          Text(StringManager.badge.tr()),
          Text(StringManager.ride.tr()),
        ],
      ),
    );
  }
}
