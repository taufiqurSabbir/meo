
import 'package:general/src/features/payment/presentation/view/components/dollars_view.dart';

import '../../../../../../reels_viewer/reels_viewer.dart';
import 'coins_view.dart';
import 'diamond_view.dart';

class CoinsTabBarView extends StatelessWidget {
  final TabController controller;
  final TabController dollarsController;

  const CoinsTabBarView({
    required this.controller,
    required this.dollarsController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return TabBarView(
      controller: controller,
      clipBehavior: Clip.none,
      physics: const NeverScrollableScrollPhysics(), // Disable swipe

      children: [
        const CoinsView(),
        if (
        !(StringManager.userType[1]! ||
            StringManager.userType[2]! ))
        const DiamondView(),

          TabBarView(
            controller: dollarsController,
            physics: const AlwaysScrollableScrollPhysics(), // Disable swipe

            children: const [
              DollarsView(
                // dollarsController: dollarsController,
              ),
              SizedBox(),
              SizedBox(),
              SizedBox(),
            ],
          ),
      ],
    );
  }
}
