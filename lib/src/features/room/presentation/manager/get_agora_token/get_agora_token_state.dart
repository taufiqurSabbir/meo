part of 'get_agora_token_bloc.dart';

class GetAgoraTokenState extends Equatable {
  final AgoraTokensEntity? token;
  final String? message;
  final RequestState requestState;

  const GetAgoraTokenState({
    this.requestState=RequestState.idle,
    this.message='',
    this.token,
  });

  GetAgoraTokenState copyWith({
    AgoraTokensEntity? token,
    String? message,
    RequestState? requestState,
  }) {
    return GetAgoraTokenState(
        message: message ?? this.message,
        requestState: requestState ?? this.requestState,
        token: token ?? token);
  }

  @override
  List<Object?> get props => [token, message, requestState];
}
