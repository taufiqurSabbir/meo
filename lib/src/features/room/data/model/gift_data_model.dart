import 'package:general/src/features/room/domain/entities/gift_data_entity.dart';

class GiftDataModel extends GiftDataEntity {
  const GiftDataModel({
    required super.giftId,
    required super.img,
    required super.giftBanner,
    required super.giftImg,
    required super.numberOfGift,
    required super.roomGiftsPrice,
    required super.isPlural,
    required super.showBanner,
    required super.type,
    required super.giftPrice,
    required super.isFamousGift,
  });

  // copyWith method for GiftData
  @override
  GiftDataModel copyWith({
    String? giftId,
    String? img,
    String? giftBanner,
    String? giftImg,
    String? numberOfGift,
    String? roomGiftsPrice,
    bool? isPlural,
    bool? isFamousGift,
    bool? showBanner,
    String? type,
    String? giftPrice,
  }) {
    return GiftDataModel(
      giftId: giftId ?? this.giftId,
      img: img ?? this.img,
      giftBanner: giftBanner ?? this.giftBanner,
      giftImg: giftImg ?? this.giftImg,
      numberOfGift: numberOfGift ?? this.numberOfGift,
      roomGiftsPrice: roomGiftsPrice ?? this.roomGiftsPrice,
      isPlural: isPlural ?? this.isPlural,
      showBanner: showBanner ?? this.showBanner,
      type: type ?? this.type,
      giftPrice: giftPrice ?? this.giftPrice,
      isFamousGift: isFamousGift ?? this.isFamousGift,
    );
  }

  // Conversion to GiftDataEntity
  GiftDataEntity toEntity() {
    return GiftDataEntity(
      giftId: giftId,
      img: img,
      giftBanner: giftBanner,
      giftImg: giftImg,
      numberOfGift: numberOfGift,
      roomGiftsPrice: roomGiftsPrice,
      isPlural: isPlural,
      showBanner: showBanner,
      type: type,
      giftPrice: giftPrice,
      isFamousGift: isFamousGift,
    );
  }

  // Conversion from GiftDataEntity to GiftData
  static GiftDataModel fromEntity(GiftDataEntity entity) {
    return GiftDataModel(
      giftId: entity.giftId,
      img: entity.img,
      giftBanner: entity.giftBanner,
      giftImg: entity.giftImg,
      numberOfGift: entity.numberOfGift,
      roomGiftsPrice: entity.roomGiftsPrice,
      isPlural: entity.isPlural,
      showBanner: entity.showBanner,
      type: entity.type,
      giftPrice: entity.giftPrice,
      isFamousGift: entity.isFamousGift,
    );
  }
}
