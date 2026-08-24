import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';

abstract class OnRoomEvents extends Equatable {
  const OnRoomEvents();
}

class InitRoomEvent extends OnRoomEvents {
  @override
  List<Object?> get props => [];
}

class GetBackGroundEvent extends OnRoomEvents {
  @override
  List<Object?> get props => [];
}

class ExitRoomEvent extends OnRoomEvents {
  final String roomId;

  const ExitRoomEvent({required this.roomId});

  @override
  List<Object?> get props => [roomId];
}

class RemovePassRoomEvent extends OnRoomEvents {
  final String roomId;

  const RemovePassRoomEvent({required this.roomId});

  @override
  List<Object?> get props => [roomId];
}

class UpMicEvent extends OnRoomEvents {
  final String roomId;
  final String userId;
  final String position;
  final bool isSwitch;
  final bool? isForce;
  final bool? isUpdateOwner;
  final bool? isDeleteAfterOwnerLeft;

  const UpMicEvent(
      {required this.isSwitch,
      required this.roomId,
      required this.userId,
      required this.position,
      this.isForce,
      this.isUpdateOwner,
      this.isDeleteAfterOwnerLeft});

  @override
  List<Object?> get props => [
        roomId,
        userId,
        position,
        isSwitch,
        isForce,
        isUpdateOwner,
        isDeleteAfterOwnerLeft
      ];
}

class LeaveMicEvent extends OnRoomEvents {
  final String roomId;
  final String userId;

  const LeaveMicEvent({required this.roomId, required this.userId});

  @override
  List<Object?> get props => [roomId, userId];
}

class MuteMicEvent extends OnRoomEvents {
  final String roomId;
  final String position;

  const MuteMicEvent({required this.roomId, required this.position});

  @override
  List<Object?> get props => [roomId, position];
}

class UnMuteMicEvent extends OnRoomEvents {
  final String roomId;
  final String position;

  const UnMuteMicEvent({required this.roomId, required this.position});

  @override
  List<Object?> get props => [roomId, position];
}

class LockMicEvent extends OnRoomEvents {
  final String roomId;
  final String position;
  final BuildContext context;

  const LockMicEvent({
    required this.roomId,
    required this.position,
    required this.context,
  });

  @override
  List<Object?> get props => [roomId, position, context];
}

class UnLockMicEvent extends OnRoomEvents {
  final String roomId;
  final String position;
  final BuildContext context;

  const UnLockMicEvent({
    required this.roomId,
    required this.position,
    required this.context,
  });

  @override
  List<Object?> get props => [roomId, position, context];
}

class LockCommentsEvent extends OnRoomEvents {
  final String roomId;

  const LockCommentsEvent({
    required this.roomId,
  });

  @override
  List<Object?> get props => [
        roomId,
      ];
}

class UnLockCommentsEvent extends OnRoomEvents {
  final String roomId;

  const UnLockCommentsEvent({
    required this.roomId,
  });

  @override
  List<Object?> get props => [
        roomId,
      ];
}

class ChangeModeRoomEvent extends OnRoomEvents {
  final String roomId;
  final String roomMode;
  final String gameId;

  const ChangeModeRoomEvent({
    required this.roomId,
    required this.roomMode,
    required this.gameId,
  });

  @override
  List<Object?> get props => [roomId, roomMode, gameId];
}

class RemoveChatRoomEvent extends OnRoomEvents {
  final String ownerId;

  const RemoveChatRoomEvent({required this.ownerId});

  @override
  List<Object?> get props => [ownerId];
}

class BanUserFromWritingEvent extends OnRoomEvents {
  final String ownerId;
  final String? userId;
  final String? time;
  final String type;

  const BanUserFromWritingEvent(
      {required this.type, required this.ownerId, this.userId, this.time});

  @override
  List<Object?> get props => [ownerId, userId, time, type];
}

class SendPobUpEvent extends OnRoomEvents {
  final String ownerId;
  final String message;

  const SendPobUpEvent({required this.ownerId, required this.message});

  @override
  List<Object?> get props => [ownerId, message];
}

class HideRoomEvent extends OnRoomEvents {
  const HideRoomEvent();

  @override
  List<Object?> get props => [];
}

class DisposeHideRoomEvent extends OnRoomEvents {
  const DisposeHideRoomEvent();

  @override
  List<Object?> get props => [];
}

class SendYallowBannerEvent extends OnRoomEvents {
  final String roomId;
  final String message;

  const SendYallowBannerEvent({required this.roomId, required this.message});

  @override
  List<Object?> get props => [roomId, message];
}

class ChangeGameModeRoomEvent extends OnRoomEvents {
  final String ownerId;
  final String gameId;

  const ChangeGameModeRoomEvent({required this.ownerId, required this.gameId});

  @override
  List<Object?> get props => [ownerId, gameId];
}