part of 'admin_room_bloc.dart';

abstract class AdminRoomEvents extends Equatable {
  @override
  List<Object?> get props => [];
}

class AddAdminEvent extends AdminRoomEvents {
  final String ownerId;
  final String userId;
  final String name;
  final BuildContext context;
  final String roomId;

  AddAdminEvent(
      {required this.ownerId,
      required this.roomId,
      required this.name,
      required this.context,
      required this.userId});
  @override
  List<Object?> get props => [ownerId, userId, context, name, roomId];
}

class RemoveAdminEvent extends AdminRoomEvents {
  final String ownerId;
  final String userId;
  final String name;
  final BuildContext context;
  final String roomId;

  RemoveAdminEvent(
      {required this.ownerId,
      required this.roomId,
      required this.userId,
      required this.name,
      required this.context});
  @override
  List<Object?> get props => [ownerId, userId, name, context, roomId];
}

class GetAdminsEvent extends AdminRoomEvents {
  final String ownerId;
  final String roomId;
  final bool isLoading;

  GetAdminsEvent(
      {required this.ownerId, required this.roomId, this.isLoading = true});
  @override
  List<Object?> get props => [ownerId, roomId, isLoading];
}

class RemoveAdminsLocallyEvent extends AdminRoomEvents {
  final String userId;

  RemoveAdminsLocallyEvent({required this.userId});
  @override
  List<Object?> get props => [userId];
}
