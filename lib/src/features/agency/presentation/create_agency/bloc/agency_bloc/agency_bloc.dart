import 'package:general/src/features/agency/agency.dart';
import 'package:general/src/core/index.dart';

part 'agency_event.dart';
part 'agency_state.dart';

class AgencyBloc extends Bloc<BaseAgencyEvent, AgencyState> {
  final AgencyRequestInfoUC agencyRequestInfoUseCase;
  final CancelAgencyUC cancelAgencyUseCase;

  AgencyBloc({
    required this.agencyRequestInfoUseCase,
    required this.cancelAgencyUseCase,
  }) : super(const AgencyState()) {
    on<AgencyReqInfoEvent>(_agencyRequestInfoEvent);
    on<CancelAgencyEvent>(_cancelAgencyEvent);
  }

  Future<void> _agencyRequestInfoEvent(
      AgencyReqInfoEvent event,
      Emitter<AgencyState> emit,
      ) async {
    // Emit loading state
    emit(state.copyWith(state: RequestState.loading));

    final result = await agencyRequestInfoUseCase.call();

    result.fold(
          (left) {
        // Emit error state and show toast
        emit(state.copyWith(
          state: RequestState.error,
          message: NetworkExceptions.getErrorMessage(left),

        ));
        Methods.showToast(
          event.context!,
          message: NetworkExceptions.getErrorMessage(left),
          isError: true
        );
      },
          (right) {
        // Emit loaded state and show toast
        emit(state.copyWith(
          state: RequestState.loaded,
          requestInfo: right.data,
        ));
        Methods.showToast(
          event.context!,
          message: right.data != null
              ? 'Request info loaded successfully'
              : 'No request info found',
        );
      },
    );
  }

  Future<void> _cancelAgencyEvent(
      CancelAgencyEvent event,
      Emitter<AgencyState> emit,
      ) async {
    // Emit loading state for cancel agency
    emit(state.copyWith(state: RequestState.loading));

    final result = await cancelAgencyUseCase.call();

    result.fold(
          (left) {
        // Emit error state and show toast
        emit(state.copyWith(
          state: RequestState.error,
          message: NetworkExceptions.getErrorMessage(left),

        ));
        Methods.showToast(
          event.context!,
          message: NetworkExceptions.getErrorMessage(left),
          isError: true
        );
      },
          (right) {
        // Emit loaded state and show toast
        emit(state.copyWith(
          state: RequestState.loaded,
          message: right.message,
        ));
        Methods.showToast(
          event.context!,
          message: right.message,
        );
      },
    );
  }
}
