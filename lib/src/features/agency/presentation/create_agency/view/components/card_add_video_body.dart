part of 'package:general/src/features/agency/presentation/create_agency/view/create_agency_screen.dart';

// class _CardAddVideoBody extends StatelessWidget {
//   const _CardAddVideoBody({
//     required this.onTap,
//     required this.video,
//     required this.videoPlayerController,
//     required this.onRemoveTapped,
//   });
//   final VoidCallback onTap, onRemoveTapped;
//   final File? video;
//   final VideoPlayerController? videoPlayerController;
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
//         borderRadius:20.radius,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           TextWidget(
//             StringManager.addVideoTitle.tr(),
//             overflow: TextOverflow.clip,
//             style: TextStyle(
//               fontSize: 16.sp,
//               color: ColorManager.black,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           15.hBox,
//           TextWidget(
//             StringManager.addVideoSubtitle.tr(),
//             overflow: TextOverflow.clip,
//             style: TextStyle(
//               fontSize: 15.sp,
//               color: ColorManager.grey.withOpacity(0.6),
//             ),
//           ),
//           40.hBox,
//           if (video != null && videoPlayerController != null) ...{
//             ClipRRect(
//               borderRadius:20.radius,
//               child: SizedBox(
//                 height: ScreenUtil().screenHeight* 0.20,
//                 width: ScreenUtil().screenHeight,
//                 child: Stack(
//                   fit: StackFit.expand,
//                   children: [
//                     CustomVideoPlayer(
//                       customVideoPlayerController: CustomVideoPlayerController(
//                         context: context,
//                         videoPlayerController: videoPlayerController!,
//                         customVideoPlayerSettings:
//                             const CustomVideoPlayerSettings(
//                           controlBarDecoration: BoxDecoration(
//                             color: Color.fromRGBO(0, 0, 0, 0.5),
//                             borderRadius: BorderRadius.zero,
//                           ),
//                         ),
//                       ),
//                     ),
//                     Positioned(
//                       top: 15.h,
//                       right: 15.w,
//                       child: CircleAvatar(
//                         radius: 25.r,
//                         backgroundColor: Colors.red.shade600,
//                         child: IconButton(
//                           onPressed: onRemoveTapped,
//                           icon: const Icon(CupertinoIcons.clear, size: 20),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           } else ...{
//             InkWell(
//               onTap: onTap,
//               child: Container(
//                 height: ScreenUtil().screenHeight * 0.10,
//                 width: ScreenUtil().screenHeight * 0.10,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF7F9F6),
//                   borderRadius:20.radius,
//                   image:  DecorationImage(
//                     scale: 4.0,
//                     image: AssetImage(AssetsManager.camera),
//                   ),
//                 ),
//               ),
//             ),
//           },
//         ],
//       ),
//     );
//   }
// }
