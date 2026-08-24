// import 'package:flutter/cupertino.dart';
// import 'package:general/reels_viewer/reels_viewer.dart';
// import 'package:general/src/features/room/presentation/gifts/gift.dart';
// import 'package:general/src/features/room/presentation/room_controller.dart';
//
// class GiftViewer extends StatelessWidget {
//   const GiftViewer({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<GiftBloc, GiftState>(
//         bloc: di<GiftBloc>(),
//         builder: (context, state) {
//           if (state.isShowGift == true &&
//               state.gift != "" &&
//               state.giftType == ShowGiftType.svga) {
//             return state.isFamousGift == true
//                 ? ValueListenableBuilder<bool>(
//                     valueListenable: RoomData.instance.minimizeGiftFamous,
//                     builder: (context, isMinimize, child) {
//                       return Stack(
//                         children: [
//                           CacheSVGAWidget(
//                             svgaUrl: EndPoints.getImage(state.gift),
//                             height: isMinimize
//                                 ? (ScreenUtil().screenWidth / 1.15).h
//                                 : ScreenUtil().screenHeight,
//                             width: isMinimize
//                                 ? (ScreenUtil().screenWidth / 1.15).w
//                                 : ScreenUtil().screenWidth,
//                             isShowGift: true,
//                           ),
//                           Positioned(
//                             top: 50.h,
//                             right: 20.h,
//                             child: InkWell(
//                               onTap: () async {
//                                 bool newValue =
//                                     !RoomData.instance.minimizeGiftFamous.value;
//                                 await HiveManager().saveData<bool>(
//                                   KeysManager.roomsBox,
//                                   KeysManager.minimizeGift,
//                                   newValue,
//                                 );
//                                 RoomData.instance.minimizeGiftFamous.value =
//                                     newValue;
//                               },
//                               child: Icon(
//                                 isMinimize
//                                     ? CupertinoIcons.fullscreen
//                                     : CupertinoIcons.fullscreen_exit,
//                                 color: Colors.white,
//                                 size: 30.h,
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   )
//                 : CacheSVGAWidget(
//                     svgaUrl: EndPoints.getImage(state.gift),
//                     isShowGift: true,
//                   );
//           } else if (state.isShowGift && state.giftType == ShowGiftType.mp4) {
//             return state.isFamousGift == true
//                 ? ValueListenableBuilder<bool>(
//                     valueListenable: RoomData.instance.minimizeGiftFamous,
//                     builder: (context, isMinimize, child) {
//                       return Stack(
//                         children: [
//                           CacheVideoWidget(
//                             height: isMinimize
//                                 ? (ScreenUtil().screenWidth / 1.15).h
//                                 : ScreenUtil().screenHeight,
//                             width: isMinimize
//                                 ? (ScreenUtil().screenWidth / 1.15).w
//                                 : ScreenUtil().screenWidth,
//                             videoUrl: EndPoints.getImage(state.gift),
//                             isShowGift: true,
//                           ),
//                           Positioned(
//                             top: 50.h,
//                             right: 20.h,
//                             child: InkWell(
//                               onTap: () async {
//                                 bool newValue =
//                                     !RoomData.instance.minimizeGiftFamous.value;
//                                 await HiveManager().saveData<bool>(
//                                   KeysManager.roomsBox,
//                                   KeysManager.minimizeGift,
//                                   newValue,
//                                 );
//                                 RoomData.instance.minimizeGiftFamous.value =
//                                     newValue;
//                               },
//                               child: Icon(
//                                 isMinimize
//                                     ? CupertinoIcons.fullscreen
//                                     : CupertinoIcons.fullscreen_exit,
//                                 color: Colors.white,
//                                 size: 30.h,
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   )
//                 : Stack(
//                     children: [
//                       SizedBox(
//                         height: MediaQuery.of(context).size.height * 0.105,
//                       ),
//                       Align(
//                         alignment: Alignment.bottomCenter,
//                         child: SizedBox(
//                           height: MediaQuery.of(context).size.height * 0.730,
//                           width: MediaQuery.of(context).size.width,
//                           child: CacheVideoWidget(
//                             videoUrl: EndPoints.getImage(state.gift),
//                             isShowGift: true,
//                           ),
//                         ),
//                       ),
//                     ],
//                   );
//           }
//         });
//   }
// }
