//
// import 'package:equatable/equatable.dart';
//
// abstract class LuckyGiftAnaimationManagerEvent extends Equatable {
//   const LuckyGiftAnaimationManagerEvent();
// }


abstract class BaseLuckyGiftAnaimationManagerEvent {
  const BaseLuckyGiftAnaimationManagerEvent();
}

class LuckyGiftAnaimationManagerEvent
    extends BaseLuckyGiftAnaimationManagerEvent {
  final String image;
  final List<int> index;
  final List<String> ids;
  bool? fromRtm;
  final String reciverName;
  final String senderName;
  final String senderImage;
  final String? giftPrice;
  final int? giftPriceT;
  final int? giftNum;
  final int totalWin;

  LuckyGiftAnaimationManagerEvent(
      {this.giftPrice,
      required this.image,
      required this.index,
      required this.ids,
      this.fromRtm,
      required this.reciverName,
      required this.senderName,
      required this.giftNum,
      required this.giftPriceT,
      required this.totalWin,
      required this.senderImage});
}

class InitLuckyGiftAnaimationManagerEvent
    extends BaseLuckyGiftAnaimationManagerEvent {
  const InitLuckyGiftAnaimationManagerEvent();
}
