part of'charisma_bloc.dart';

abstract class CharismaEvent extends Equatable {
  const CharismaEvent();
}

class InitCharismaEvent extends CharismaEvent {
  const InitCharismaEvent();
  @override
  List<Object?> get props => [];
}

class StartCharismaEvent extends CharismaEvent {
  final String roomId;

  const StartCharismaEvent({required this.roomId});
  @override
  List<Object?> get props => [roomId];
}

class GetCharismaExtraDataEvent extends CharismaEvent {
  final String roomId;
  const GetCharismaExtraDataEvent({required this.roomId});
  @override
  List<Object?> get props => [roomId];
}

class ResetCharismaEvent extends CharismaEvent {
  final String roomId;
  final BuildContext context;
  const ResetCharismaEvent({required this.roomId,required this.context});
  @override
  List<Object?> get props => [roomId,context];
}

class UpdateCharismaEvent extends CharismaEvent {
  final List<CharismaModel> data;

  const UpdateCharismaEvent({required this.data});
  @override
  List<Object?> get props => [data];
}
