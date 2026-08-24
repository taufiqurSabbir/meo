// part of 'package:general/src/features/chats/presentation/chats/view/chats_page.dart';

import '../../../../../../core/index.dart';
import '../../../../../../core/widgets/md_indicator.dart';

class TabBarBody extends StatelessWidget {
  const TabBarBody({super.key, required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ScreenUtil().screenWidth * 0.55,
      child: TabBar(
        controller: controller,
        overlayColor: WidgetStateColor.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding:context.paddingSymmetric(vertical: -2.5.h, horizontal: 35.w),
        dividerHeight: 0,
        isScrollable: false,
        splashFactory: NoSplash.splashFactory,
        labelPadding: context.paddingSymmetric(horizontal:  6),
        unselectedLabelStyle:
        context.bodyLarge.colorExt(ColorManager.headerColor.withOpacity(0.8)).w400.size(18),
        labelStyle: context.bodyLarge.bold.size(18).colorExt(ColorManager.headerColor),
        indicator: MDIndicator(
          radius: 20.r,
          indicatorSize: MDIndicatorSize.normal,
          indicatorHeight: 4,
          indicatorWidth: 30.w,
          indicatorColor: ColorManager.headerColor,
        ),
        tabs: [
          FittedBox(child: Text(StringManager.messages.tr())),
          FittedBox(child: Text(StringManager.friends.tr())),
        ],
      ),
    );
  }
}
