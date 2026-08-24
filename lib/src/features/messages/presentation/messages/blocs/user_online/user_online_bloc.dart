import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

part 'user_online_event.dart';
part 'user_online_state.dart';

class UserOnlineBloc extends Bloc<BaseUserOnlineEvent, UserOnlineState> {
  final OnlineUserUC _onlineUserUC;
  UserOnlineBloc(this._onlineUserUC) : super(const UserOnlineState()) {
    on<UserOnlineEvent>(_userOnlineEvent);
    
  }

  Future<void> _userOnlineEvent(
    UserOnlineEvent event,
    Emitter<UserOnlineState> emit,
  ) async {
    emit(state.copyWith(reqState: RequestState.loading, online: 0));
    final result = await _onlineUserUC.call(event.userId ?? "");
    result.fold(
      (left) => emit(state.copyWith(reqState: RequestState.error)),
      (right) => emit(
        state.copyWith(online: right, reqState: RequestState.loaded),
      ),
    );
  }
}
