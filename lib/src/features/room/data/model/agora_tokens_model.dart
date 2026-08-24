

import 'package:general/src/features/room/domain/entities/agora_tokens_entity.dart';

class AgoraTokensModel extends AgoraTokensEntity {
  const AgoraTokensModel({
    required super.rtmToken,
    required super.rtcToken,
  });

  factory AgoraTokensModel.fromJson(Map<String, dynamic> json) {
    return (AgoraTokensModel(
      rtmToken: json["rtm_token"],
      rtcToken: json["rtc_token"],
    ));
  }

  @override
  List<Object?> get props => [rtmToken, rtcToken];
}
