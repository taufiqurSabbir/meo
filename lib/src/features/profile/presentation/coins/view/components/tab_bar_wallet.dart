part of '../coins_page.dart';

class TabBarRechargeWidget extends StatelessWidget {
  final TabController controller;
  const TabBarRechargeWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42.h,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: 50.radius,
          color: const Color(0xffE1DFDF),
        ),
        child: TabBar(
          dividerHeight: 0,
          indicatorSize: TabBarIndicatorSize.tab,

          padding: context.paddingSymmetric(
            horizontal: 5,
            vertical: 4,
          ),
          controller: controller,
          labelColor: const Color(0xff3C3C4B),
          unselectedLabelColor: const Color(0xff7A7A7A),
          unselectedLabelStyle: context.bodyLarge.w400,
          labelStyle: context.bodyLarge.w400,
          indicator: BoxDecoration(
            borderRadius: 50.radius,
            color: ColorManager.white,
          ),
          tabs: [
            Padding(
              padding:context.paddingSymmetric(horizontal: 20),
              child: Text(StringManager.gold.tr()),
            ),
            Padding(
              padding:context.paddingSymmetric(horizontal: 20),
              child: Text(StringManager.diamond.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
