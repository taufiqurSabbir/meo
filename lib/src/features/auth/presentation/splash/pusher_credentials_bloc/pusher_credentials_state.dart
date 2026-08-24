part of 'pusher_credentials_bloc.dart';


class PusherCredentialStates extends Equatable {
  final RequestState reqState;
  final PusherCredentialModel? credentialData;
  final String message;

  const PusherCredentialStates(
      {this.reqState = RequestState.idle, this.credentialData, this.message=''});



  PusherCredentialStates copyWith({
    RequestState? reqState,
    PusherCredentialModel? credentialData,
    String? message,
  }) {
    return PusherCredentialStates(
      reqState: reqState ?? this.reqState,
      credentialData: credentialData ?? this.credentialData,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
    credentialData,
    message,
    reqState,
  ];
}
