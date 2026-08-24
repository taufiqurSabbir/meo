import 'package:general/src/features/room/domain/use_case/kick_microphone.dart';

import '../../../../../core/index.dart';

part 'kick_microphone_event.dart';

part 'kick_microphone_state.dart';

class KickMicrophoneBloc
    extends Bloc<BaseKickMicrophoneEvent, KickMicrophoneState> {
  final KickMicroPhoneUC useCase;

  KickMicrophoneBloc(this.useCase) : super(const KickMicrophoneState()) {
    on<KickMicrophoneEvent>((event, emit) async {
      emit(state.copyWith(state: RequestState.loading));
      final result = await useCase(KickOutParameter(roomId: event.roomId));

      result.fold(
        (l) {
          emit(state.copyWith(
              state: RequestState.error,
              success: NetworkExceptions.getErrorMessage(l)));
        },
        (r) {
          emit(state.copyWith(state: RequestState.loaded, success: r));
        },
      );
    });
  }
}
