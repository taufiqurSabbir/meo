import 'package:general/src/features/auth/data/model/pusher_credential_model.dart';
import 'package:general/src/features/room/presentation/room_controller.dart';
import '../../../../../../reels_viewer/reels_viewer.dart';
import '../../../domain/use_cases/pusher_credentials_uc.dart';
part 'pusher_credentials_event.dart';
part 'pusher_credentials_state.dart';

class PusherCredentialsBloc
    extends Bloc<PusherCredentialsEvent, PusherCredentialStates> {
  final PusherCredentialsUc _pusherCredentialsUc;

  PusherCredentialsBloc(this._pusherCredentialsUc)
      : super(const PusherCredentialStates()) {
    on<FetchPusherCredentials>(_fetchPusherCredentials);
  }

  void _fetchPusherCredentials(
    FetchPusherCredentials event,
    Emitter<PusherCredentialStates> emit,
  ) async {
    emit(state.copyWith(reqState: RequestState.loading));
    final result = await _pusherCredentialsUc();

    result.fold(
      (left) {
        emit(
          state.copyWith(
            reqState: RequestState.error,
            message: NetworkExceptions.getErrorMessage(left),
          ),
        );
      },
      (right) {
        emit(
          state.copyWith(
            reqState: RequestState.loaded,
            message: right.message,
            credentialData: right.data,
          ),
        );
        RoomData.instance.pusherCredential =
            right.data ?? PusherCredentialModel();
        di<FetchUserDataBloc>().add(InitPusherEvents(pusherData: right.data));
      },
    );
  }
}
