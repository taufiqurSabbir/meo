part of 'user_online_bloc.dart';

class UserOnlineState extends Equatable {
  final int online;
  final RequestState reqState;

  const UserOnlineState({
    this.online = 0,
    this.reqState = RequestState.loading,
  });

  UserOnlineState copyWith({
    int? online,
    RequestState? reqState,
  }) {
    return UserOnlineState(
      online: online ?? this.online,
      reqState: reqState ?? this.reqState,
    );
  }

  @override
  List<Object?> get props => [online, reqState];
}
