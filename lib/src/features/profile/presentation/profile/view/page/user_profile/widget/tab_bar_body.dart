part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';

class _TabBarBody extends StatelessWidget {
  const _TabBarBody({required this.controller, required this.isMyProfile});

  final TabController controller;
  final bool isMyProfile;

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
        indicatorPadding:
            EdgeInsets.symmetric(vertical: -2.5.h, horizontal: 15.w),
        dividerHeight: 0,
        indicatorColor: ColorManager.black,
        labelPadding: context.paddingOnly(start: 10),
        unselectedLabelStyle:
            context.bodyMedium.colorExt(ColorManager.greyTextColor).size(16),
        labelStyle:
            context.bodyMedium.size(16).colorExt(ColorManager.blackColor),
        tabs: [
          Text(StringManager.profile.tr()),
          Text(StringManager.moment.tr()),
          if(ConstantsManager.isReelsVisible)Text(StringManager.reels.tr()),
        ],
      ),
    );
  }
}
