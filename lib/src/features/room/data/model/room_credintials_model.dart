import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/domain/entities/room_credintials_entity.dart';

class AppConfigModel extends AppConfigEntity {
  const AppConfigModel({
    required super.agoraAppId,
    required ZegoModel super.zego,
    required super.library,
    required super.isAutoPreview,
  });

  factory AppConfigModel.fromJson(Map<String, dynamic> json) {
    return AppConfigModel(
      agoraAppId: parseValue<String>(json['agora_app_id'], ""),
      zego: ZegoModel.fromJson(json['zego'] ?? ''),
      library: parseValue<String>(json['library'], ""),
      isAutoPreview: parseValue<bool>(json['is_auto_preview'], true),
    );
  }
}

class ZegoModel extends ZegoEntity {
  const ZegoModel({
    required super.serverSecret,
    required super.appId,
    required super.appSign,
    required super.hasFilter,
    required super.liveType,
  });

  factory ZegoModel.fromJson(Map<String, dynamic> json) {
    return ZegoModel(
      serverSecret: parseValue<String>(json['server_secret'], ""),
      appId: parseValue<String>(json['app_id'], ""),
      appSign: parseValue<String>(json['app_sign'], ""),
      liveType: parseValue<String>(json['live_type'], ""),
      hasFilter: parseValue<bool>(json['filter'], false),
    );
  }
}
