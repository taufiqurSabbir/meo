import 'package:general/src/core/index.dart';

class PusherCredentialModel extends Equatable {
  String? appId;
  String? appKey;
  String? appSecret;
  String? appCluster;

  PusherCredentialModel({
    this.appId,
    this.appKey,
    this.appSecret,
    this.appCluster,
  });

  PusherCredentialModel.fromJson(Map<String, dynamic> json) {
    appId = parseValue<String>(json['app_id'], '');
    appKey = parseValue<String>(json['app_key'], '');
    appSecret = parseValue<String>(json['app_secret'], '');
    appCluster = parseValue<String>(json['app_cluster'], '');
  }

  @override
  List<Object?> get props => [
        appId,
        appCluster,
        appKey,
        appSecret,
      ];
}
