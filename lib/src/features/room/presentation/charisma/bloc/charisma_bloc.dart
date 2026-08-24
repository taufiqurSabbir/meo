import 'dart:async';
import 'package:general/src/features/room/data/model/charisma_model.dart';
import 'package:general/src/features/room/domain/use_case/get_charisma_extra_data_uc.dart';
import 'package:general/src/features/room/domain/use_case/reset_charisma_uc.dart';
import 'package:general/src/features/room/domain/use_case/start_charisma_uc.dart';
import '../../../../../core/index.dart';

part 'charisma_event.dart';
part 'charisma_state.dart';

class CharismaBloc extends Bloc<CharismaEvent, CharismaState> {
  final StartCharismaUC startCharismaUC;
  final GetCharismaExtraDataUC getCharismaExtraDataUC;
  final ResetCharismaUC resetCharismaUC;

  CharismaBloc({
    required this.startCharismaUC,
    required this.getCharismaExtraDataUC,
    required this.resetCharismaUC,
  }) : super(const CharismaState()) {
    on<StartCharismaEvent>(startCharisma);
    on<GetCharismaExtraDataEvent>(getCharismaExtraData);
    on<ResetCharismaEvent>(resetCharisma);
    on<InitCharismaEvent>(initialCharisma);
    on<UpdateCharismaEvent>(updateCharisma);
  }

  Future<void> startCharisma(
      StartCharismaEvent event, Emitter<CharismaState> emit) async {
    emit(state.copyWith(reqStateStart: RequestState.loading));
    final result = await startCharismaUC.call(event.roomId);

    result.fold(
      (l) {
        emit(state.copyWith(
            errorMsgStart: NetworkExceptions.getErrorMessage(l),
            reqStateStart: RequestState.error));
      },
      (r) => emit(
        state.copyWith(
          stateCharisma: r.data!['charisma_status'],
          reqStateStart: RequestState.loaded,
        ),
      ),
    );
  }

  Future<void> getCharismaExtraData(
      GetCharismaExtraDataEvent event, Emitter<CharismaState> emit) async {
    emit(state.copyWith(reqStateExtraData: RequestState.loading));
    final result = await getCharismaExtraDataUC.call(event.roomId);

    result.fold(
      (left) => emit(state.copyWith(
          errorMsgExtraData: NetworkExceptions.getErrorMessage(left),
          reqStateExtraData: RequestState.error)),
      (right) => emit(
        state.copyWith(
          data: right.data,
          reqStateExtraData: RequestState.loaded,
        ),
      ),
    );
  }

 Future<void> resetCharisma(
    ResetCharismaEvent event,
    Emitter<CharismaState> emit,
) async {
  emit(state.copyWith(reqStateReset: RequestState.loading));
  final result = await resetCharismaUC.call(event.roomId);

  result.fold(
    (left) {
      final updatedData = state.data
          ?.map((item) => CharismaModel(
                userId: item.userId,
                total: 0,
                position: item.position,
              ))
          .toList();

      emit(
        state.copyWith(
          data: updatedData,
          reqStateReset: RequestState.error,
          errorMsgReset: NetworkExceptions.getErrorMessage(left),
        ),
      );
    },
    (right) {
      emit(
        state.copyWith(
          data: state.data,
          reqStateReset: RequestState.loaded,
        ),
      );
      Methods.showToast(event.context, message: right.message);
    },
  );
}


  Future<void> initialCharisma(
      InitCharismaEvent event, Emitter<CharismaState> emit) async {
    emit(state.copyWith(data: null));
  }

  Future<void> updateCharisma(
  UpdateCharismaEvent event,
  Emitter<CharismaState> emit,
) async {
  emit(state.copyWith(reqStateExtraData: RequestState.idle));

  final List<CharismaModel> temp = List.of(state.data ?? []);

  for (final newItem in event.data) {
    final existingIndex = temp.indexWhere((user) => user.userId == newItem.userId);

    if (existingIndex != -1) {
      temp[existingIndex] = newItem;
    } else {
      temp.add(newItem);
    }
  }

  emit(state.copyWith(
    data: temp,
    reqStateExtraData: RequestState.loaded,
  ));
}

}
