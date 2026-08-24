
import 'package:equatable/equatable.dart';

class AppConfigEntity extends Equatable {
  final String agoraAppId;
  final ZegoEntity zego;
  final String library;
  final bool isAutoPreview;

  const AppConfigEntity({
    required this.agoraAppId,
    required this.zego,
    required this.library,
    required this.isAutoPreview,
  });

  @override
  List<Object> get props => [agoraAppId, zego, library, isAutoPreview];
}

class ZegoEntity extends Equatable {
  final String serverSecret;
  final String appId;
  final String appSign;
  final String liveType;
  final bool hasFilter;

  const ZegoEntity({
    required this.serverSecret,
    required this.appId,
    required this.appSign,
    required this.hasFilter,
    required this.liveType,
  });

  @override
  List<Object> get props => [serverSecret, appId, appSign, hasFilter, liveType];
}