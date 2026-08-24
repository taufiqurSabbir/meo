class GiftDataEntity {
  final String giftId;
  final String img;
  final String giftBanner;
  final String giftImg;
  final String numberOfGift;
  final String roomGiftsPrice;
  final bool isPlural;
  final bool showBanner;
  final bool? isFamousGift;
  final String type;
  final String giftPrice;

  const GiftDataEntity({
    required this.giftId,
    required this.img,
    required this.giftBanner,
    required this.giftImg,
    required this.numberOfGift,
    required this.roomGiftsPrice,
    required this.isPlural,
    required this.showBanner,
    required this.type,
    required this.giftPrice,
    this.isFamousGift,
  });

  // copyWith method for the entity
  GiftDataEntity copyWith({
    String? giftId,
    String? img,
    String? giftBanner,
    String? giftImg,
    String? numberOfGift,
    String? roomGiftsPrice,
    bool? isPlural,
    bool? showBanner,
    bool? isFamousGift,
    String? type,
    String? giftPrice,
  }) {
    return GiftDataEntity(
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
}
