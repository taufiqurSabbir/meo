import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';

class RoomHandlerBloc extends Bloc<RoomHandlerEvents, RoomHandlerStates> {
  final EnterRoomUC enterRoomUC;

  RoomHandlerBloc({required this.enterRoomUC})
      : super(InitialHandlerRoomStates()) {
    on<EnterRoomEvent>(
      (event, emit) async {
        emit(EnterRoomLaoding());
        final result = await enterRoomUC(
          EnterRoomParameter(
            roomId: event.roomId,
            roomPassword: event.roomPassword,
            isVip: event.isVip,
          ),
        );
        result.fold(
          (left) {
            emit(
              EnterRoomErrorMessageState(
                errorMessage: NetworkExceptions.getErrorMessage(left),
              ),
            );
          },
          (right) {
            emit(EnterRoomSuccesMessageState(room: right.data!));
          },
        );
      },
    );
  }
}
