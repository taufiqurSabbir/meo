part of '../medals_page.dart';

class _HeaderBody extends StatelessWidget {
  const _HeaderBody({required this.index, required this.pageController});

  final int index;
  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 237.h,
      decoration: BoxDecoration(
        color: ColorManager.primary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppBarWidget(
            backgroundColor: ColorManager.transparent,
            title: index == 1
                ? StringManager.myRoomBadge.tr()
                : StringManager.myBadge.tr(),
            titleStyle:
                context.bodyLarge.bold.colorExt(ColorManager.whiteColor),
            iconColor: ColorManager.white,
          ),
          _BadgesBody(
            index: index,
          ),
          Padding(
            padding: context.paddingOnly(start: 15, bottom: 10),
            child: SmoothPageIndicator(
              controller: pageController,
              count: 2,
              effect: WormEffect(
                  dotHeight: 10.h,
                  dotWidth: 10.w,
                  activeDotColor: ColorManager.headerColor,
                  dotColor: ColorManager.timeColor.withValues(alpha: (0.5))),
            ),
          ),
        ],
      ),
    );
  }
}
