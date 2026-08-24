

part of 'package:general/src/features/agency/presentation/create_agency/view/create_agency_screen.dart';
// class _CardAddImagesBody extends StatelessWidget {
//   const _CardAddImagesBody({
//     required this.onTapFrontId,
//     required this.onTapBackId,
//     required this.frontIdCard,
//     required this.backIdCard,
//   });
//   final VoidCallback onTapFrontId, onTapBackId;
//   final File? frontIdCard, backIdCard;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: context.paddingSymmetric(
//         horizontal: 15,
//         vertical: 20,
//       ),
//       decoration: BoxDecoration(
//         color: ColorManager.white,
//         borderRadius: 20.radius,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           TextWidget(
//             StringManager.addImagesTitle.tr(),
//             style: TextStyle(
//               fontSize:16.sp,
//               color: ColorManager.black,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           10.hBox,
//           TextWidget(
//             StringManager.addImagesSubtitle.tr(),
//             overflow: TextOverflow.clip,
//             style: TextStyle(
//               fontSize: 15.sp,
//               color: ColorManager.grey.withOpacity(0.6),
//             ),
//           ),40.hBox,
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               InkWell(
//                 onTap: onTapFrontId,
//                 child: Container(
//                   height:15.h,
//                   width:15.w,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFF7F9F6),
//                     borderRadius:15.radius,
//                     image: frontIdCard != null
//                         ? DecorationImage(
//                             image: FileImage(File('${frontIdCard?.path}')),
//                             fit: BoxFit.cover,
//                           )
//                         :  DecorationImage(
//                             scale: 4.0,
//                             image: AssetImage(AssetsManager.camera),
//                           ),
//                   ),
//                 ),
//               ),
//               20.wBox,
//               InkWell(
//                 onTap: onTapBackId,
//                 child: Container(
//                   height: 15.h,
//                   width: 15.w,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFF7F9F6),
//                     borderRadius:20.radius,
//                     image: backIdCard != null
//                         ? DecorationImage(
//                             image: FileImage(File('${backIdCard?.path}')),
//                             fit: BoxFit.cover,
//                           )
//                         :  DecorationImage(
//                             scale: 4.0,
//                             image: AssetImage(AssetsManager.camera),
//                           ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
