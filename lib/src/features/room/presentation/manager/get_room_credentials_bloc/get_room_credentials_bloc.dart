import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room/domain/entities/room_credintials_entity.dart';
import 'package:general/src/features/room/domain/use_case/get_room_credentials.dart';

part 'get_room_credentials_event.dart';

part 'get_room_credentials_state.dart';

class GetRoomCredentialsBloc
    extends Bloc<GetRoomCredentialsEvent, GetRoomCredentialsState> {
  final GetRoomCredentialsUC useCase;

  GetRoomCredentialsBloc(this.useCase)
      : super(const GetRoomCredentialsState()) {
    on<GetRoomCredentialsEvent>((event, emit) async {
      final result = await useCase();
      result.fold((l) {
        emit(
          state.copyWith(
            requestState: RequestState.error,
            message: NetworkExceptions.getErrorMessage(l),
          ),
        );
      }, (r) {
        emit(
          state.copyWith(
            requestState: RequestState.loaded,
            entity: r.data,
          ),
        );
      });
    });
  }
}
