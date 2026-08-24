// part of 'package:general/src/features/agency/presentation/host_agency/view/component/agency_outer/agency_outer_screen.dart';
//
// class _HeaderBody extends StatelessWidget {
//   const _HeaderBody({
//     required this.showAgencyModel,
//   });
//
//   final ShowAgencyModel? showAgencyModel;
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: context.paddingOnly(start: 10, end: 10, top: 10),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: context.paddingSymmetric(horizontal: 10),
//             child: Row(
//               children: [
//                 ImageViewWidget(
//                   url: showAgencyModel?.image ?? '',
//                   height: 90.w,
//                   width: 90.w,
//                   radius: 150.r,
//                 ),
//                 10.wBox,
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       FittedBox(
//                         child: TextWidget(
//                           showAgencyModel?.name ?? "",
//                           style: context.bodyMedium.w600
//                               .colorExt(ColorManager.black),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                       7.hBox,
//                       Row(
//                         children: [
//                           TextWidget(
//                             "ID: ${showAgencyModel?.id ?? 0}",
//                             style: TextStyle(
//                                 color:
//                                     ColorManager.black.withValues(alpha: (0.7)),
//                                 fontSize: 10.sp,
//                                 fontWeight: FontWeight.w400),
//                           ),
//                           ImageWidget(
//                             height: 13.h,
//                             width: 13.w,
//                             image: AssetsManager.copyFamily1,
//                           ),
//                         ],
//                       ),
//                       7.hBox,
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.start,
//                         children: [
//                           ImageWidget(
//                             height: 13.h,
//                             width: 13.w,
//                             image: AssetsManager.fire2,
//                           ),
//                           5.wBox,
//                           TextWidget(
//                             "${showAgencyModel?.numOfHosts ?? 0}/${showAgencyModel?.numOdMemebrs ?? 0}",
//                             style: context.bodySmall.w600.size(14),
//                           ),
//                         ],
//                       ),
//                       8.hBox,
//                       LinearPercentIndicator(
//                         padding: EdgeInsets.zero,
//                         barRadius: 10.radiusCircular,
//                         width: 150.w,
//                         lineHeight: 6.h,
//                         percent: ((showAgencyModel?.numOdMemebrs ?? 0.0) /
//                                 (showAgencyModel?.numOfHosts ?? 0.0)),
//                         backgroundColor:
//                             ColorManager.grey.withValues(alpha: (0.5)),
//                         progressColor: ColorManager.greenText,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
