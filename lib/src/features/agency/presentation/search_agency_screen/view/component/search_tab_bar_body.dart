

part of 'package:general/src/features/agency/presentation/search_agency_screen/view/search_for_agency_screen.dart';
class _SearchTabBar extends StatelessWidget {
  final List<String> titles;
  final TabController controller;
  const _SearchTabBar({
    required this.titles,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 35.h,
      child: TabBar(
        labelPadding: context.paddingSymmetric(
          horizontal: 30,
        ),
        overlayColor: WidgetStateColor.transparent,
        controller: controller,
        automaticIndicatorColorAdjustment: false,
        indicator: MDIndicator(
          radius: 20.r,
          indicatorSize: MDIndicatorSize.normal,
          indicatorHeight: 4,
          indicatorWidth: 40.w,
          indicatorColor: ColorManager.primary,
        ),
        dividerHeight: 0,
        padding: EdgeInsets.zero,
        labelStyle: context.bodyMedium.colorExt(ColorManager.blackColor)
            .size(15).copyWith( fontFamily: "NotoSans", overflow: TextOverflow.ellipsis,),
        unselectedLabelColor: ColorManager.blackColor,
        tabs: [
          for (int i = 0; i < titles.length; i++) Tab(text: titles[i].tr()),
        ],
      ),
    );
  }
}
