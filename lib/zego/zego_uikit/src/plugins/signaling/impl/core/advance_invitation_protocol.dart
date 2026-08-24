// Project imports:
import 'package:general/zego/zego_uikit/zego_uikit.dart';

class ZegoUIKitAdvanceInvitationSendProtocol {
  ZegoUIKitAdvanceInvitationSendProtocol.empty();

  ZegoUIKitAdvanceInvitationSendProtocol({
    required this.inviter,
    required this.invitees,
    required this.type,
    required this.customData,
  });

  ZegoUIKitUser inviter = ZegoUIKitUser.empty();
  List<String> invitees = const [];
  int type = -1;
  String customData = '';

  @override
  String toString() {
    return toJson().toString();
  }

  static bool typeOf(Map<String, dynamic> json) {
    Set<String> requiredKeys = {
      'inviter',
      'invitees',
      'type',
      'custom_data',
    };

    final keysValid = requiredKeys.every((key) => json.containsKey(key));
    if (keysValid) {
      /// web's invitees\'s value is map, flutter is list
      if (json.containsKey('invitees')) {
        final jsonInvitees = json['invitees'];
        ZegoLoggerService.logInfo(
          'invitees:$jsonInvitees',
          tag: 'uikit',
          subTag: 'ZegoUIKitAdvanceInvitationSendProtocol',
        );

        if (jsonInvitees is List) {
          bool isStringList =
              jsonInvitees.every((element) => element is String);

          ZegoLoggerService.logInfo(
            'is a string list:$isStringList',
            tag: 'uikit',
            subTag: 'ZegoUIKitAdvanceInvitationSendProtocol',
          );

          if (!isStringList) {
            /// from web
            return false;
          }
        }
      }
    }

    return keysValid;
  }

  Map<String, dynamic> toJson() => {
        'inviter': inviter,
        'invitees': invitees,
        'type': type,
        'custom_data': customData,
      };

  factory ZegoUIKitAdvanceInvitationSendProtocol.fromJson(
      Map<String, dynamic> json) {
    return ZegoUIKitAdvanceInvitationSendProtocol(
      inviter: ZegoUIKitUser.fromJson(
        json['inviter'] as Map<String, dynamic>? ?? {},
      ),
      invitees: List<String>.from(json['invitees']),
      type: json['type'] as int? ?? -1,
      customData: json['custom_data'] as String? ?? '',
    );
  }
}

class ZegoUIKitAdvanceInvitationAcceptProtocol {
  ZegoUIKitAdvanceInvitationAcceptProtocol.empty();

  ZegoUIKitAdvanceInvitationAcceptProtocol({
    required this.inviter,
    required this.customData,
  });

  /// accept invitation from [inviter]
  ZegoUIKitUser inviter = ZegoUIKitUser.empty();

  /// [invitee]'s [customData]
  String customData = '';

  Map<String, dynamic> toJson() => {
        'inviter': inviter,
        'custom_data': customData,
      };

  factory ZegoUIKitAdvanceInvitationAcceptProtocol.fromJson(
      Map<String, dynamic> json) {
    return ZegoUIKitAdvanceInvitationAcceptProtocol(
      inviter: ZegoUIKitUser.fromJson(
        json['inviter'] as Map<String, dynamic>? ?? {},
      ),
      customData: json['custom_data'],
    );
  }
}
