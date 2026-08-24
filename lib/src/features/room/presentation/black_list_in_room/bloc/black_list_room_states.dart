part of 'black_list_room_bloc.dart';


class BlockListRoomStates extends Equatable {
  final List<UserEntity> users;
  final RequestState reqState;
  final String fetchUsersMessage;
  final String removeUserMsg;
  final RequestState removeUserReqState;

  const BlockListRoomStates({
    this.users = const [],
    this.removeUserMsg = '',
    this.fetchUsersMessage = '',
    this.reqState = RequestState.idle,
    this.removeUserReqState = RequestState.idle,
  });

  BlockListRoomStates copyWith({
    List<UserEntity>? users,
    String? removeUserMsg,
    String? fetchUsersMessage,
    RequestState? reqState,
    RequestState? removeUserReqState,
  }) {
    return BlockListRoomStates(
      users: users ?? this.users,
      removeUserMsg: removeUserMsg ?? this.removeUserMsg,
      fetchUsersMessage: fetchUsersMessage ?? this.fetchUsersMessage,
      reqState: reqState ?? this.reqState,
      removeUserReqState:
      removeUserReqState ?? this.removeUserReqState,
    );
  }

  @override
  List<Object?> get props => [
    users,
    removeUserMsg,
    fetchUsersMessage,
    reqState,
    removeUserReqState,
      ];
}
