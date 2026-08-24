part of 'kick_microphone_bloc.dart';

abstract class BaseKickMicrophoneEvent extends Equatable {
  const BaseKickMicrophoneEvent();
}
 class KickMicrophoneEvent extends BaseKickMicrophoneEvent {
  final String roomId;
  const KickMicrophoneEvent({required this.roomId});

  @override
  List<Object?> get props => [roomId];
}
