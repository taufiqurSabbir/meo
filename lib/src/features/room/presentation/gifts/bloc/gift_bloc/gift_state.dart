part of 'gift_bloc.dart';

class GiftState extends Equatable {
  final bool showBanner;
  final bool isShowIntroFullScreen;
  final String price;
  final String gift;
  final bool isShowGift;
  final bool isVisible;
  final bool isFamousGift;
  final Map<String, dynamic>? bannerData;
  final int giftId;
  final int giftPrice;
  final int numOfGift;
  final ShowGiftType? giftType;

  const GiftState({
    this.showBanner = false,
    this.isShowIntroFullScreen = false,
    this.price = '',
    this.gift = '',
    this.isVisible = false,
    this.isShowGift = false,
    this.isFamousGift = false,
    this.giftId = 0,
    this.giftPrice = 0,
    this.numOfGift = -1,
    this.bannerData,
    this.giftType,
  });

  GiftState copyWith({
    bool? showBanner,
    bool? isShowIntroFullScreen,
    String? price,
    String? gift,
    bool? isVisible,
    bool? isFamousGift,
    bool? isShowGift,
    int? giftId,
    int? giftPrice,
    int? numOfGift,
    ShowGiftType? giftType,
    Map<String, dynamic>? bannerData,
  }) {
    return GiftState(
      showBanner: showBanner ?? this.showBanner,
      isShowIntroFullScreen:
          isShowIntroFullScreen ?? this.isShowIntroFullScreen,
      price: price ?? this.price,
      gift: gift ?? this.gift,
      isVisible: isVisible ?? this.isVisible,
      isShowGift: isShowGift ?? this.isShowGift,
      giftId: giftId ?? this.giftId,
      giftPrice: giftPrice ?? this.giftPrice,
      numOfGift: numOfGift ?? this.numOfGift,
      giftType: giftType ?? this.giftType,
      isFamousGift: isFamousGift ?? this.isFamousGift,
      bannerData: bannerData ?? this.bannerData,
    );
  }

  @override
  List<Object?> get props => [
        showBanner,
        isShowIntroFullScreen,
        price,
        gift,
        isVisible,
        isShowGift,
        numOfGift,
        giftPrice,
        giftId,
        giftType,
        isFamousGift,
        bannerData
      ];
}
