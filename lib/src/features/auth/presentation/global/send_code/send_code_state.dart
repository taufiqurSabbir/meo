part of 'send_code_bloc.dart';

class SendCodeState extends Equatable {
  final RequestState requestState;
  final String message;

  const SendCodeState({
    this.requestState = RequestState.idle,
    this.message = '',
  });


  SendCodeState copyWith({
    RequestState? requestState,
    String? message,
  }) {
    return SendCodeState(
      requestState: requestState ?? this.requestState,
      message: message ?? this.message,
    );
  }

  @override
  List<Object> get props => [requestState, message];
}

