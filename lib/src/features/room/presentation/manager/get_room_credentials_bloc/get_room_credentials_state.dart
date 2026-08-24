part of 'get_room_credentials_bloc.dart';

class GetRoomCredentialsState extends Equatable {
  final RequestState requestState;
  final String message;
  final AppConfigEntity? entity;

  const GetRoomCredentialsState({
     this.requestState=RequestState.idle,
    this.message = '',
    this.entity,
  });

  GetRoomCredentialsState copyWith({
    RequestState? requestState,
    String? message,
    AppConfigEntity? entity,
  }) {
    return GetRoomCredentialsState(
      requestState: requestState ?? this.requestState,
      message: message ?? this.message,
      entity: entity ?? this.entity,
    );
  }

  @override
  List<Object?> get props => [requestState, message, entity];
}
