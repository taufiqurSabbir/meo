import 'package:general/src/features/games/games.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

import '../../../../../../../../core/widgets/md_indicator.dart';

class VisitorTabBar extends StatelessWidget {
  final TabController controller;
  final int usersNo;

  const VisitorTabBar(
      {super.key, required this.controller, required this.usersNo});

  @override
  Widget build(BuildContext context) {
    return TabBar(
      tabAlignment: TabAlignment.start,
      controller: controller,
      overlayColor: WidgetStateColor.transparent,
      dividerHeight: 0,
      isScrollable: true,
      splashFactory: NoSplash.splashFactory,
      labelPadding: context.paddingSymmetric(horizontal: 15, vertical: 5),
      indicator: MDIndicator(
        radius: 20.r,
        indicatorSize: MDIndicatorSize.normal,
        indicatorHeight: 3,
        indicatorWidth: 30.w,
        indicatorColor: ColorManager.black,
      ),
      tabs: [
        TextWidget(
          MainController.streamType.value == "audio"
              ? StringManager.onlineUser.tr()
              : "${StringManager.onlineUser.tr()} ($usersNo)",
          style: context.bodyLarge.bold.colorExt(ColorManager.blackColor),
        ),
        TextWidget(
          MainController.streamType.value == "audio" ? StringManager.roomManager.tr() : StringManager.liveManager.tr(),
          style: context.bodyLarge.bold.colorExt(ColorManager.blackColor),
        ),
      ],
    );
  }
}
