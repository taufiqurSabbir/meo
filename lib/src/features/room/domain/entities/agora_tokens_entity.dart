import 'package:equatable/equatable.dart';

class AgoraTokensEntity extends Equatable {
  final String rtmToken;
  final String rtcToken;

  const AgoraTokensEntity({required this.rtmToken, required this.rtcToken});

  @override
  List<Object?> get props => [rtmToken, rtcToken];
}