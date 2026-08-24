// import 'package:general/src/core/index.dart';
// import 'package:general/src/features/games/presentation/ranking/bloc/controller_time.dart';

// class RankTimer extends StatefulWidget {
//   final CountdownType countdownType;
//   final int index;
//   static final ValueNotifier<int> daysWeeklyNotifier = ValueNotifier<int>(0);
//   static final ValueNotifier<int> daysMonthlyNotifier = ValueNotifier<int>(0);
//   static final ValueNotifier<int> hoursNotifier = ValueNotifier<int>(0);
//   static final ValueNotifier<int> minuteNotifier = ValueNotifier<int>(0);
//   static final ValueNotifier<int> secondNotifier = ValueNotifier<int>(0);
//   const RankTimer({
//     super.key,
//     this.countdownType = CountdownType.daily,
//     required this.index,
//   });

//   @override
//   State<RankTimer> createState() => _RankTimerState();
// }

// class _RankTimerState extends State<RankTimer> {
//   @override
//   void initState() {
//     RankTimeController.instance.onUpdateDailyTimeLeft();
//     if (widget.countdownType == CountdownType.weekly) {
//       RankTimeController.instance.onUpdateWeeklyTimeLeft();
//     } else if (widget.countdownType == CountdownType.monthly) {
//       RankTimeController.instance.onUpdateMonthlyTimeLeft();
//     }
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Directionality(
//           textDirection: TextDirection.ltr,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: [
//               30.wBox,
//               TextWidget(StringManager.countDown.tr()
//               ,style: context.bodyLarge.bold.colorExt(const Color(0xffB18A91),),
//               ),
//               if (widget.countdownType == CountdownType.weekly)
//                 Row(
//                   children: [
//                     ValueListenableBuilder<int>(
//                       valueListenable: RankTimer.daysWeeklyNotifier,
//                       builder: (context, days, child) {
//                         return _buildTimerBox(days.toString(), widget.index);
//                       },
//                     ),
//                     _colon(widget.index),
//                   ],
//                 ),
//               if (widget.countdownType == CountdownType.monthly)
//                 Row(
//                   children: [
//                     ValueListenableBuilder<int>(
//                       valueListenable: RankTimer.daysMonthlyNotifier,
//                       builder: (context, days, child) {
//                         return _buildTimerBox(days.toString(), widget.index);
//                       },
//                     ),
//                     _colon(widget.index),
//                   ],
//                 ),
//               ValueListenableBuilder<int>(
//                 valueListenable: RankTimer.hoursNotifier,
//                 builder: (context, hour, child) {
//                   return _buildTimerBox(hour.toString(), widget.index);
//                 },
//               ),
//               _colon(widget.index),
//               ValueListenableBuilder<int>(
//                 valueListenable: RankTimer.minuteNotifier,
//                 builder: (context, minute, child) {
//                   return _buildTimerBox(minute.toString(), widget.index);
//                 },
//               ),
//               _colon(widget.index),
//               ValueListenableBuilder<int>(
//                 valueListenable: RankTimer.secondNotifier,
//                 builder: (context, seconds, child) {
//                   return _buildTimerBox(
//                       seconds.toString().padLeft(2, '0'), widget.index);
//                 },
//               ),
//             ],
//           ),
//         )
//       ],
//     );
//   }

//   Widget _buildTimerBox(String value, int index) {
//     return Text(
//       value,
//       style: context.bodyLarge.bold.colorExt(
//         const Color(0xffB18A91),
//       ),
//     );
//   }

//   Widget _colon(int index) {
//     return Text(
//       ":",
//       style: context.bodyMedium.bold
//           .colorExt(const Color(0xffB18A91))
//           .size(20),
//     );
//   }
// }
