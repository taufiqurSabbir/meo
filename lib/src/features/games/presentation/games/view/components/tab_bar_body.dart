part of 'package:general/src/features/games/presentation/games/view/games_page.dart';

// class _TabBarBody extends StatelessWidget {
//   const _TabBarBody({required this.controller});
//
//   final TabController controller;
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         SizedBox(
//           width: ScreenUtil().screenWidth * 0.4,
//           child: TabBar(
//             physics: const NeverScrollableScrollPhysics(),
//             overlayColor: WidgetStateColor.transparent,
//             indicatorPadding:
//                 context.paddingSymmetric(vertical: -2.5.h, horizontal: 5.w),
//             indicatorSize: TabBarIndicatorSize.label,
//             dividerHeight: 0,
//             //tabAlignment: TabAlignment.start,
//             indicatorColor: ColorManager.black,
//             controller: controller,
//             isScrollable: false,
//             unselectedLabelStyle:
//                 context.bodyMedium.colorExt(ColorManager.textColor),
//             labelStyle: context.bodyMedium.w600,
//             tabs: [
//               TextWidget(StringManager.games.tr()),
//               // TextWidget(StringManager.meet.tr()),
//             ],
//           ),
//         ),
//         const Spacer(),
//         IconButton(
//           onPressed: () => context.pushNamedRoute(Routes.rankScreen,arguments: 0),
//           icon: SvgPicture.asset(
//             AssetsManager.cup,
//             height: 24.h,
//             width: 24.w,
//           ),
//         ),
//       ],
//     );
//   }
// }
