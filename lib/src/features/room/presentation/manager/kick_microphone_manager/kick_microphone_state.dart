part of 'kick_microphone_bloc.dart';

class KickMicrophoneState extends Equatable {
  final String success;
  final RequestState state;

  const KickMicrophoneState({
    this.success = '',
    this.state = RequestState.idle,
  });

  KickMicrophoneState copyWith({
    String? success,
    RequestState? state,
  }) {
    return KickMicrophoneState(
      success: success ?? this.success,
      state: state ?? this.state,
    );
  }

  @override
  List<Object?> get props => [success, state];
}
