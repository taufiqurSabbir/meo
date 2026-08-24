import 'package:general/src/core/index.dart';

class ConfigModel extends Equatable {
  final bool? isAuth;
  final bool? isShowChargeAgencies;
  final bool? isForce;
  final bool? isLastVersion;
  final bool? isUpdateGiftCache;
  final bool? isUpdateAgencyBadges;
  final bool? isUpdateWabbles;
  final bool? isUpdateBubbles;
  final bool? isUpdateSuperBoomVideos;
  final bool? isUpdateFrameCache;
  final bool? isUpdateExtraCache;
  final bool? isUpdateIntroCache;
  final bool? isUpdateEmojiCache;
  final bool? isProfileFrameUpdated;
  final bool? isColorUpdated;
  final bool? isBackgroundUpdated;
  final bool? isDisableChat;
  final bool? isShowReels;
  final bool? isUpdateGamesImage;
  final bool? colorTime;
  final bool? isShowCinemaMode;
  final bool? isShowLive;
  final String? roomBG;
  final bool? isShowRoomActivity;
  final String? appURL;

  const ConfigModel({
    this.isBackgroundUpdated,
    this.isUpdateAgencyBadges,
    this.isForce,
    this.isAuth,
    this.isUpdateEmojiCache,
    this.isUpdateIntroCache,
    this.isLastVersion,
    this.isUpdateWabbles,
    this.isUpdateBubbles,
    this.isUpdateGiftCache,
    this.isUpdateFrameCache,
    this.isUpdateExtraCache,
    this.isDisableChat,
    this.isColorUpdated,
    this.isProfileFrameUpdated,
    this.isShowChargeAgencies,
    this.isShowReels,
    this.isUpdateGamesImage,
    this.isUpdateSuperBoomVideos,
    this.colorTime,
    this.isShowCinemaMode,
    this.isShowLive,
    this.roomBG,
    this.isShowRoomActivity,
    this.appURL,
  });

  factory ConfigModel.fromJson(Map<String, dynamic> json) {
    return ConfigModel(
      isAuth: parseValue<bool>(json['is_auth'], false),
      isForce: parseValue<bool>(json['is_force'], false),

      isLastVersion: parseValue<bool>(json['is_last_version'], false),

      /// cache
      isUpdateWabbles: parseValue<bool>(json['cache_update']['wapple'], false),
      isUpdateBubbles:
          parseValue<bool>(json['cache_update']['bubble_frame'], false),
      isProfileFrameUpdated: parseValue<bool>(
          json['cache_update']['profile_frame_updated'], false),
      isUpdateAgencyBadges: parseValue<bool>(json['badges-agency'], false),

      /////
      isUpdateExtraCache:
          parseValue<bool>(json['cache_update']['extras'], false),
      isUpdateFrameCache:
          parseValue<bool>(json['cache_update']['frames'], false),
      isUpdateGiftCache: parseValue<bool>(json['cache_update']['gifts'], false),
      isUpdateEmojiCache:
          parseValue<bool>(json['cache_update']['emoji'], false),
      isUpdateIntroCache:
          parseValue<bool>(json['cache_update']['intro'], false),
      isDisableChat: parseValue<bool>(json["enable_chat"], false),
      isShowReels: parseValue<bool>(json["reel_status"], false),
      isColorUpdated:
          parseValue<bool>(json['cache_update']['color_time'], false),
      isBackgroundUpdated:
          parseValue<bool>(json['cache_update']['background'], false),
      isShowChargeAgencies:
          parseValue<bool>(json['is_show_shipping_agencies'], false),
      isUpdateGamesImage: parseValue<bool>(json['images'], false),
      isUpdateSuperBoomVideos:
          parseValue<bool>(json['cache_update']['room_boom_videos'], false),
      colorTime: parseValue<bool>(json['cache_update']['color_time'], false),
      isShowCinemaMode: parseValue<bool>(json['youtube_status'], false),
      isShowLive: parseValue<bool>(json['live_status'], false),
      roomBG: parseValue<String>(json['default_room_background'], ''),
      isShowRoomActivity:
          parseValue<bool>(json['is_show_room_activity'], false),
      appURL: parseValue<String>(json['app_url'], ""),
    );
  }

  @override
  List<Object?> get props => [
        isAuth,
        isLastVersion,
        isForce,
        isUpdateExtraCache,
        isUpdateFrameCache,
        isUpdateGiftCache,
        isUpdateIntroCache,
        isUpdateAgencyBadges,
        isUpdateEmojiCache,
        isProfileFrameUpdated,
        isColorUpdated,
        isBackgroundUpdated,
        isUpdateWabbles,
        isUpdateBubbles,
        isShowChargeAgencies,
        isShowReels,
        isDisableChat,
        isUpdateGamesImage,
        isUpdateSuperBoomVideos,
        colorTime,
        roomBG,
        isShowRoomActivity,
        appURL,
      ];
}

class ConfigModelBody {
  final String appVersion;
  final String devicePlatform;

  const ConfigModelBody({
    required this.appVersion,
    required this.devicePlatform,
  });
}
