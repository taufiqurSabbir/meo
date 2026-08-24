import 'dart:async';

import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/room.dart';

class FetchGiftBloc extends Bloc<FetchGiftEvent, FetchGiftsStates> {
  final FetchGiftsUC _fetchGiftsUC;

  FetchGiftBloc(this._fetchGiftsUC) : super(const FetchGiftsStates()) {
    on<FetchAppGiftEvent>(_fetchAppGiftEvent);
    on<FetchEventGiftEvent>(_fetchEventGiftEvent);
    on<FetchLuckyGiftEvent>(_fetchLuckyGiftEvent);
    on<FetchSpecialGiftEvent>(_fetchSpecialGiftEvent);
    on<FetchFamousGiftEvent>(_fetchFamousGiftEvent);
    on<FetchMomentGiftEvent>(_fetchMomentGiftEvent);
    on<FetchCountryGiftEvent>(_fetchCountryGiftEvent);
    on<FetchVipGiftEvent>(_fetchVipGiftEvent);
    on<FetchBagGiftEvent>(_fetchBagGiftEvent);
  }

  Future<void> _fetchAppGiftEvent(FetchAppGiftEvent event,
      Emitter<FetchGiftsStates> emit,) async {
    final result = await _fetchGiftsUC(event.type);

    result.fold(
          (failure) =>
          emit(
            state.copyWith(
              appMessage: NetworkExceptions.getErrorMessage(failure),
              appReqState: RequestState.error,
            ),
          ),
          (success) =>
          emit(
            state.copyWith(
              appGifts: success.data,
              appReqState: RequestState.loaded,
            ),
          ),
    );
  }

  Future<void> _fetchSpecialGiftEvent(FetchSpecialGiftEvent event,
      Emitter<FetchGiftsStates> emit,) async {
    final result = await _fetchGiftsUC(event.type);
    result.fold(
          (failure) =>
          emit(
            state.copyWith(
              specialMessage: NetworkExceptions.getErrorMessage(failure),
              specialReqState: RequestState.error,
            ),
          ),
          (success) =>
          emit(
            state.copyWith(
              specialGifts: success.data,
              specialReqState: RequestState.loaded,
            ),
          ),
    );
  }

  Future<void> _fetchCountryGiftEvent(FetchCountryGiftEvent event,
      Emitter<FetchGiftsStates> emit,) async {
    final result = await _fetchGiftsUC(event.type);
    result.fold(
          (failure) =>
          emit(
            state.copyWith(
              countryMessage: NetworkExceptions.getErrorMessage(failure),
              countryReqState: RequestState.error,
            ),
          ),
          (success) =>
          emit(
            state.copyWith(
              countryGifts: success.data,
              countryReqState: RequestState.loaded,
            ),
          ),
    );
  }

  Future<void> _fetchVipGiftEvent(FetchVipGiftEvent event,
      Emitter<FetchGiftsStates> emit,) async {
    final result = await _fetchGiftsUC(event.type);
    result.fold(
          (failure) =>
          emit(
            state.copyWith(
              vipMessage: NetworkExceptions.getErrorMessage(failure),
              vipReqState: RequestState.error,
            ),
          ),
          (success) =>
          emit(
            state.copyWith(
              vipGifts: success.data,
              vipReqState: RequestState.loaded,
            ),
          ),
    );
  }

  Future<void> _fetchFamousGiftEvent(FetchFamousGiftEvent event,
      Emitter<FetchGiftsStates> emit,) async {
    final result = await _fetchGiftsUC(event.type);
    result.fold(
          (failure) =>
          emit(
            state.copyWith(
              famousMessage: NetworkExceptions.getErrorMessage(failure),
              famousReqState: RequestState.error,
            ),
          ),
          (success) =>
          emit(
            state.copyWith(
              famousGifts: success.data,
              famousReqState: RequestState.loaded,
            ),
          ),
    );
  }

  Future<void> _fetchLuckyGiftEvent(FetchLuckyGiftEvent event,
      Emitter<FetchGiftsStates> emit,) async {
    final result = await _fetchGiftsUC(event.type);
    result.fold(
          (failure) =>
          emit(
            state.copyWith(
              luckyMessage: NetworkExceptions.getErrorMessage(failure),
              luckyReqState: RequestState.error,
            ),
          ),
          (success) =>
          emit(
            state.copyWith(
              luckyGifts: success.data,
              luckyReqState: RequestState.loaded,
            ),
          ),
    );
  }

  Future<void> _fetchMomentGiftEvent(FetchMomentGiftEvent event,
      Emitter<FetchGiftsStates> emit,) async {
    final result = await _fetchGiftsUC(event.type);
    result.fold(
          (failure) =>
          emit(
            state.copyWith(
              momentMessage: NetworkExceptions.getErrorMessage(failure),
              momentReqState: RequestState.error,
            ),
          ),
          (success) =>
          emit(
            state.copyWith(
              momentGifts: success.data,
              momentReqState: RequestState.loaded,
            ),
          ),
    );
  }

  Future<void> _fetchEventGiftEvent(FetchEventGiftEvent event,
      Emitter<FetchGiftsStates> emit,) async {
    final result = await _fetchGiftsUC(event.type);

    result.fold(
          (failure) =>
          emit(
            state.copyWith(
              eventMessage: NetworkExceptions.getErrorMessage(failure),
              eventReqState: RequestState.error,
            ),
          ),
          (success) =>
          emit(
            state.copyWith(
              eventGifts: success.data,
              eventReqState: RequestState.loaded,
            ),
          ),
    );
  }

  Future<void> _fetchBagGiftEvent(FetchBagGiftEvent event,
      Emitter<FetchGiftsStates> emit,) async {
    final result = await _fetchGiftsUC(11);

    result.fold(
          (failure) =>
          emit(
            state.copyWith(
              bagMessage: NetworkExceptions.getErrorMessage(failure),
              bagReqState: RequestState.error,
            ),
          ),
          (success) =>
          emit(
            state.copyWith(
              bagGifts: success.data ,


              //  bagGifts: success.data?.map((gift) => gift as GiftsExtendedEntity).toList(),
              bagReqState: RequestState.loaded,
            ),
          ),
    );
  }
}
