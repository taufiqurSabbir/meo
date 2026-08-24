import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/controller/gift_controller.dart';

part 'gift_event.dart';
part 'gift_state.dart';

class GiftBloc extends Bloc<GiftEvent, GiftState> {
  GiftBloc() : super(const GiftState()) {
    on<ShowGiftsEvent>(
      (event, emit) {
        emit(
          state.copyWith(
            gift: event.pathGift,
            isFamousGift: event.isFamousGift ?? false,
            isShowGift: event.isShowGift,
            giftType: event.giftType,
            isShowIntroFullScreen: event.isShowIntroFullScreen ?? true,
          ),
        );

        // If this is showing a gift (not hiding), update showTime for the first gift in queue
        if (event.isShowGift && event.pathGift.isNotEmpty) {
          if (GiftController().normalGiftsToShow.isNotEmpty) {
            final firstGift = GiftController().normalGiftsToShow.first;
            final uniqueId = firstGift['uniqueId'] as String?;
            if (uniqueId != null) {
              GiftController().updateGiftShowTime(uniqueId);
            }
          }
        }
      },
    );

    on<ShowBannerEvent>((event, emit) {
      emit(
        state.copyWith(
          showBanner: event.show,
          bannerData: state.bannerData,
        ),
      );
    });

    on<UpdateRoomGiftsPriceEvent>((event, emit) {
      emit(state.copyWith(price: event.price));
    });

    on<SetVideoVisibilityEvent>((event, emit) {
      emit(state.copyWith(isVisible: event.isVisible));
    });

    on<ChangeGiftDataEvent>(
      (event, emit) {
        emit(
          state.copyWith(
            giftId: event.giftId ?? state.giftId,
            giftPrice: event.giftPrice ?? state.giftPrice,
            numOfGift: event.numOfGift ?? state.numOfGift,
          ),
        );
      },
    );
  }
}
