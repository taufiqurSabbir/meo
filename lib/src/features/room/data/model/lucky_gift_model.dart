import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room/domain/entities/lucky_gift_entity.dart';

class LuckyGiftModel extends LuckyGiftEntity {
  const LuckyGiftModel({
    super.giftImage,
    super.receiverName,
    super.senderId,
    super.senderName,
    super.senderImg,
    super.position,
    super.receiversId,
    super.combo,
    super.giftPrice,
    super.userCoins,
    super.giftNum,
    super.giftPriceT,
    super.winTimes,
    super.totalWin,
  });

  factory LuckyGiftModel.fromJson(Map<String, dynamic> json) {
    return LuckyGiftModel(
      giftImage: parseValue<String>(json['gift_image'], ''),
      receiverName: parseValue<String>(json['receiver_name'], ''),
      senderId: parseValue<int>(json['sender_id'], 0),
      senderName: parseValue<String>(json['sender_name'], ''),
      senderImg: parseValue<String>(json['sender_img'], ''),
      giftPrice: parseValue<String>(json['session']?.toString(), ''),
      winTimes: parseValue<int>(json['cashback_percentage'], 0),
      totalWin: parseValue<int>(json['total_user_win'], 0),
      giftPriceT: parseValue<int>(json['total_price'], 0),
      // changed from 'session' to 'gift_price'
      userCoins: parseValue<String>(json['user_coins']?.toString(), ''),
      position: json['position'] != null
          ? parseValue<List<int>>(
              json['position'],
              <int>[],
            )
          : null,
      receiversId: json['receivers_ids'] != null
          ? parseValue<List<String>>(
              json['receivers_ids'],
              <String>[],
            )
          : null,

      giftNum: parseValue<int>(json['gift_num'], 0),
      combo: json['combo'] != null
          ? List<Combo>.from(json['combo'].map((e) => Combo.fromJson(e)))
          : <Combo>[],
    );
  }
}

class Combo extends ComboEntity {
  const Combo({super.status, super.data, super.errorMessage});

  factory Combo.fromJson(Map<String, dynamic> json) {
    return Combo(
      status: parseValue<int>(json['status'], 0),
      data: json['data'] != null ? WinData.fromJson(json['data']) : null,
      errorMessage: parseValue<String>(json['error_message'], ''),
    );
  }
}

class WinData extends WinDataEntity {
  const WinData(
      {super.winCoins,
      super.isWin,
      super.isPopular,
      super.commentMessage,
      super.winnerMessage});

  factory WinData.fromJson(Map<String, dynamic> json) {
    return WinData(
      winCoins: parseValue<int>(json['win_coins'], 0),
      isWin: parseValue<bool>(json['is_win'], false),
      isPopular: parseValue<bool>(json['is_popular'], false),
      commentMessage: parseValue<String>(json['comment_message'], ''),
      winnerMessage: parseValue<String>(json['winner_comment'], ''),
    );
  }
}
