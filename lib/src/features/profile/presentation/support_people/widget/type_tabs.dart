

import '../../../../../core/index.dart';

class TypeTabs extends StatelessWidget {
  final TabController typeController;

  const TypeTabs({required this.typeController, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 25.h,
      margin: context.paddingSymmetric(horizontal: 12),
      child: TabBar(
          controller: typeController,
          isScrollable: false,
          physics: const BouncingScrollPhysics(),
          labelColor: ColorManager.white,
          indicatorColor: ColorManager.white,
          dividerColor: ColorManager.transparent,
          unselectedLabelColor: ColorManager.white.withValues(alpha: (0.5 )),
          labelStyle: context.bodyLarge.w600.copyWith(fontFamily: "SegoeUi"),
          unselectedLabelStyle: context.bodyMedium.copyWith(fontFamily: "SegoeUi"),
          labelPadding: EdgeInsets.zero,
          tabs: [
            TextWidget(StringManager.rooms.tr()),
            TextWidget(StringManager.diamonds.tr()),
            TextWidget(StringManager.coins.tr()),
          ]),
    );
  }
}
