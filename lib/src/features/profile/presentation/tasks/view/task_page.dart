// import 'package:general/src/core/index.dart';
// import 'package:general/src/features/home/home.dart';
// import 'package:general/src/features/home/presentation/daily_prize/bloc/daily_prizes_bloc.dart';
//
// class TaskPage extends StatefulWidget {
//   const TaskPage({super.key});
//
//   @override
//   State<TaskPage> createState() => _TaskPageState();
// }
//
// class _TaskPageState extends State<TaskPage> {
//
//
//   @override
//   void initState() {
//     di<DailyPrizesBloc>().add(GetDailyPrizesEvent());
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: const AppBarWidget(
//         title: StringManager.task,
//       ),
//       body: Column(
//         children: [
//           15.hBox,
//           BlocBuilder<DailyPrizesBloc, DailyPrizesState>(
//             bloc: di<DailyPrizesBloc>(),
//             builder: (context, state) {
//               return HandlingDataWidget(
//                   reqState: state.requestStateGetPrize,
//                   title: StringManager.noDataYet.tr(),
//                   subTitle: StringManager.noDataYet.tr(),
//                   onTap: () {
//                     di<DailyPrizesBloc>().add(GetDailyPrizesEvent());
//                   },
//                   child: Container(
//                     height: 140.h,
//                     width: ScreenUtil().screenWidth,
//                     margin: context.paddingSymmetric(horizontal: 15),
//                     decoration: BoxDecoration(
//                       color: ColorManager.transparent,
//                       image: DecorationImage(
//                         image: AssetImage(AssetsManager.backgroundDailyPrize),
//                         fit: BoxFit.fill,
//                       ),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         5.hBox,
//                         TextWidget(
//                           textAlign: TextAlign.center,
//                           StringManager.toGetDailyPrize,
//                           style: context.bodyLarge.w500
//                               .colorExt(ColorManager.white),
//                         ),
//                         15.hBox,
//                         Container(
//                           decoration: BoxDecoration(
//                               color: ColorManager.dailyPrizeBackground,
//                               borderRadius: 16.radius
//                           ),
//                           margin: context.paddingSymmetric(
//                             horizontal: 15,),
//                           padding: context.paddingSymmetric(
//                               horizontal: 5, vertical: 5),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceAround,
//                             children: [
//                               DailyPrizeItem(
//                                 onTap: () {
//                                   if (state.dailyPrizesEntity?.currentDay ==
//                                       1 &&
//                                       state.dailyPrizesEntity?.isReceived ==
//                                           false) {
//                                     showDialog(
//                                         context: context,
//                                         builder: (context) =>
//                                             Dialog(
//                                               backgroundColor: Colors
//                                                   .transparent,
//                                               child: DailyPrizePicked(
//                                                 image: state
//                                                     .dailyPrizesEntity?.gift
//                                                     ?.image ?? '',
//                                               ),
//                                             ));
//                                     di<DailyPrizesBloc>()
//                                         .add(OpenDailyPrizesEvent());
//                                   }
//                                 },
//                                 day: 1,
//                                 isLastDay: state.dailyPrizesEntity != null &&
//                                     state.dailyPrizesEntity
//                                     !.currentDay > 1,
//                                 takenPrize: state.dailyPrizesEntity
//                                     ?.currentDay ==
//                                     1 &&
//                                     state.dailyPrizesEntity
//                                         ?.isReceived ==
//                                         true,
//                                 image: state.dailyPrizesEntity
//                                     ?.currentDay ==
//                                     1 &&
//                                     state.dailyPrizesEntity
//                                         ?.isReceived ==
//                                         false
//                                     ? state
//                                     .dailyPrizesEntity?.gift?.image ?? ''
//                                     : null,
//                                 size: 35,
//                               ),
//
//                               DailyPrizeItem(
//                                 onTap: () {
//                                   if (state.dailyPrizesEntity?.currentDay ==
//                                       2 &&
//                                       state.dailyPrizesEntity?.isReceived ==
//                                           false) {
//                                     showDialog(
//                                         context: context,
//                                         builder: (context) =>
//                                             Dialog(
//                                               backgroundColor: Colors
//                                                   .transparent,
//                                               child: DailyPrizePicked(
//                                                 image: state
//                                                     .dailyPrizesEntity?.gift
//                                                     ?.image ?? '',
//                                               ),
//                                             ));
//                                     di<DailyPrizesBloc>()
//                                         .add(OpenDailyPrizesEvent());
//                                   }
//                                 },
//                                 isLastDay: state.dailyPrizesEntity != null &&
//                                     state.dailyPrizesEntity
//                                     !.currentDay > 2,
//                                 day: 2,
//                                 takenPrize: state.dailyPrizesEntity!
//                                     .currentDay ==
//                                     2 &&
//                                     state.dailyPrizesEntity!
//                                         .isReceived ==
//                                         false,
//                                 image: state.dailyPrizesEntity
//                                     ?.currentDay ==
//                                     2 &&
//                                     state.dailyPrizesEntity
//                                         ?.isReceived ==
//                                         false
//                                     ? state
//                                     .dailyPrizesEntity!.gift!.image
//                                     : null,
//                                 size: 35,
//                               ),
//
//                               DailyPrizeItem(
//                                   size: 35,
//                                   onTap: () {
//                                     if (state.dailyPrizesEntity?.currentDay ==
//                                         3 &&
//                                         state.dailyPrizesEntity?.isReceived ==
//                                             false) {
//                                       showDialog(
//                                           context: context,
//                                           builder: (context) =>
//                                               Dialog(
//                                                 backgroundColor: Colors
//                                                     .transparent,
//                                                 child: DailyPrizePicked(
//                                                   image: state
//                                                       .dailyPrizesEntity?.gift
//                                                       ?.image ?? '',
//                                                 ),
//                                               ));
//                                       di<DailyPrizesBloc>()
//                                           .add(OpenDailyPrizesEvent());
//                                     }
//                                   },
//                                   isLastDay: state.dailyPrizesEntity != null &&
//                                       state.dailyPrizesEntity
//                                       !.currentDay > 3,
//                                   day: 3,
//                                   takenPrize: state.dailyPrizesEntity!
//                                       .currentDay ==
//                                       3 &&
//                                       state.dailyPrizesEntity!
//                                           .isReceived ==
//                                           false,
//                                   image: state.dailyPrizesEntity
//                                       ?.currentDay ==
//                                       3 &&
//                                       state.dailyPrizesEntity
//                                           ?.isReceived ==
//                                           false
//                                       ? state
//                                       .dailyPrizesEntity!.gift!.image
//                                       : null),
//
//                               DailyPrizeItem(
//                                   size: 35,
//                                   onTap: () {
//                                     if (state.dailyPrizesEntity?.currentDay ==
//                                         4 &&
//                                         state.dailyPrizesEntity?.isReceived ==
//                                             false) {
//                                       showDialog(
//                                           context: context,
//                                           builder: (context) =>
//                                               Dialog(
//                                                 backgroundColor: Colors
//                                                     .transparent,
//                                                 child: DailyPrizePicked(
//                                                   image: state
//                                                       .dailyPrizesEntity?.gift
//                                                       ?.image ?? '',
//                                                 ),
//                                               ));
//                                       di<DailyPrizesBloc>()
//                                           .add(OpenDailyPrizesEvent());
//                                     }
//                                   },
//                                   isLastDay: state.dailyPrizesEntity != null &&
//                                       state.dailyPrizesEntity
//                                       !.currentDay > 4,
//                                   day: 4,
//                                   takenPrize: state.dailyPrizesEntity!
//                                       .currentDay ==
//                                       4 &&
//                                       state.dailyPrizesEntity!
//                                           .isReceived ==
//                                           false,
//                                   image: state.dailyPrizesEntity
//                                       ?.currentDay ==
//                                       4 &&
//                                       state.dailyPrizesEntity
//                                           ?.isReceived ==
//                                           false
//                                       ? state
//                                       .dailyPrizesEntity!.gift!.image
//                                       : null),
//
//                               DailyPrizeItem(
//                                   size: 35,
//                                   onTap: () {
//                                     if (state.dailyPrizesEntity?.currentDay ==
//                                         5 &&
//                                         state.dailyPrizesEntity?.isReceived ==
//                                             false) {
//                                       showDialog(
//                                           context: context,
//                                           builder: (context) =>
//                                               Dialog(
//                                                 backgroundColor: Colors
//                                                     .transparent,
//                                                 child: DailyPrizePicked(
//                                                   image: state
//                                                       .dailyPrizesEntity?.gift
//                                                       ?.image ?? '',
//                                                 ),
//                                               ));
//                                       di<DailyPrizesBloc>()
//                                           .add(OpenDailyPrizesEvent());
//                                     }
//                                   },
//                                   isLastDay: state.dailyPrizesEntity != null &&
//                                       state.dailyPrizesEntity
//                                       !.currentDay > 5,
//                                   day: 5,
//                                   takenPrize: state.dailyPrizesEntity!
//                                       .currentDay ==
//                                       5 &&
//                                       state.dailyPrizesEntity!
//                                           .isReceived ==
//                                           false,
//                                   image: state.dailyPrizesEntity
//                                       ?.currentDay ==
//                                       5 &&
//                                       state.dailyPrizesEntity
//                                           ?.isReceived ==
//                                           false
//                                       ? state
//                                       .dailyPrizesEntity!.gift!.image
//                                       : null),
//
//                               DailyPrizeItem(
//                                   size: 35,
//                                   onTap: () {
//                                     if (state.dailyPrizesEntity?.currentDay ==
//                                         6 &&
//                                         state.dailyPrizesEntity?.isReceived ==
//                                             false) {
//                                       showDialog(
//                                           context: context,
//                                           builder: (context) =>
//                                               Dialog(
//                                                 backgroundColor: Colors
//                                                     .transparent,
//                                                 child: DailyPrizePicked(
//                                                   image: state
//                                                       .dailyPrizesEntity?.gift
//                                                       ?.image ?? '',
//                                                 ),
//                                               ));
//                                       di<DailyPrizesBloc>()
//                                           .add(OpenDailyPrizesEvent());
//                                     }
//                                   },
//                                   isLastDay: state.dailyPrizesEntity != null &&
//                                       state.dailyPrizesEntity
//                                       !.currentDay > 6,
//                                   day: 6,
//                                   takenPrize: state.dailyPrizesEntity!
//                                       .currentDay ==
//                                       6 &&
//                                       state.dailyPrizesEntity!
//                                           .isReceived ==
//                                           false,
//                                   image: state.dailyPrizesEntity
//                                       ?.currentDay ==
//                                       6 &&
//                                       state.dailyPrizesEntity
//                                           ?.isReceived ==
//                                           false
//                                       ? state
//                                       .dailyPrizesEntity!.gift!.image
//                                       : null),
//
//                               DailyPrizeItem(
//                                   size: 35,
//                                   onTap: () {
//                                     if (state.dailyPrizesEntity?.currentDay ==
//                                         7 &&
//                                         state.dailyPrizesEntity?.isReceived ==
//                                             false) {
//                                       showDialog(
//                                           context: context,
//                                           builder: (context) =>
//                                               Dialog(
//                                                 backgroundColor: Colors
//                                                     .transparent,
//                                                 child: DailyPrizePicked(
//                                                   image: state
//                                                       .dailyPrizesEntity?.gift
//                                                       ?.image ?? '',
//                                                 ),
//                                               ));
//                                       di<DailyPrizesBloc>()
//                                           .add(OpenDailyPrizesEvent());
//                                     }
//                                   },
//                                   isLastDay: state.dailyPrizesEntity != null &&
//                                       state.dailyPrizesEntity
//                                       !.currentDay > 7,
//                                   day: 7,
//                                   takenPrize: state.dailyPrizesEntity!
//                                       .currentDay ==
//                                       7 &&
//                                       state.dailyPrizesEntity!
//                                           .isReceived ==
//                                           false,
//                                   image: state.dailyPrizesEntity
//                                       ?.currentDay ==
//                                       7 &&
//                                       state.dailyPrizesEntity
//                                           ?.isReceived ==
//                                           false
//                                       ? state
//                                       .dailyPrizesEntity!.gift!.image
//                                       : null),
//
//
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ));
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }
