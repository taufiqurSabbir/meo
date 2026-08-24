part of 'black_list_room_bloc.dart';

abstract class BlockListRoomEvents extends Equatable {
  @override
  List<Object?> get props => [];
}


class RemoveUsersBlockListEvent extends BlockListRoomEvents {
  final String roomId;
  final String userId;

  RemoveUsersBlockListEvent({required this.roomId, required this.userId});
  @override
  List<Object?> get props => [roomId, userId];
}

class GetUsersBlockListEvent extends BlockListRoomEvents {
  final String roomId;

  GetUsersBlockListEvent({required this.roomId});
  @override
  List<Object?> get props => [roomId];
}
