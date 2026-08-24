import 'package:general/src/core/index.dart';

abstract class RoomHandlerEvents extends Equatable {}

class EnterRoomEvent extends RoomHandlerEvents {
  final String roomId;
  final String roomPassword;
  final int isVip;
  final BuildContext context;

  EnterRoomEvent(this.context,
      {required this.isVip, required this.roomId, required this.roomPassword});

  @override
  List<Object?> get props => [roomId, roomPassword, isVip];
}
