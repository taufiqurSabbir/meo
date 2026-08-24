part of 'pusher_credentials_bloc.dart';

sealed class PusherCredentialsEvent extends Equatable {
  const PusherCredentialsEvent();

  @override
  List<Object?> get props => [];
}

final class FetchPusherCredentials extends PusherCredentialsEvent {
  const FetchPusherCredentials();

  @override
  List<Object?> get props => [];
}
