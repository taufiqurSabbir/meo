class KeysManager {
  KeysManager._privateConstructor();

  static final KeysManager _instance = KeysManager._privateConstructor();

  factory KeysManager() {
    return _instance;
  }
  // [Boxes]
  static const String USER_BOX = "user";
  static const String MUSIC_BOX = "music";
  static const String ROOMS_BOX = "rooms";
  static const String FRAMES_BOX = "frames";
  static const String WABBLES_BOX = "wabbles";
  static const String AGENCY_BADDES_BOX = "agency_badges";
  static const String BUBBLE_PADDING_BOX = "bubble_padding";
  static const String GAMES_BOX = "games";
  static const String ROOM_USERS_BOX = "room_users";
  static const String Last_Time_Cache_Box = "last_time_cache";
  static const String roomTokensBox = "room_tokens";
  static const String rtmTokensBox = "rtm_tokens";

  //* [Keys]
  static const String LOGIN_ACCOUNTS_KEY = "login_accounts";
  static const String WABBLES_KEY = "wabbles";
  static const String GAMES_KEY = "games";
  static const String TOKEN_KEY = "user_token";
  static const String VIP_FRAMES_KEY = "frames_vip";
  static const String AGENCY_BADGES_KEY = "agency_badges";
  static const String CACHE_MUSIC_KEY = "cache_music";
  static const String LANG_CODE_KEY = "language_code";
  static const String IS_SKIPPED_ADDED_INFO_KEY = "is_skiped_added_information";
  static const String IS_SKIPPED_ONBOARDING_KEY = "is_skipped_on_boarding";
  static const String IS_SKIPPED_LANGUAGE_KEY = "is_skipped_language";

  static const String MINIMIZE_GIFT_KEY = "minimize_gift";
  static const String ACCEPT_YOUTUBE_TERMS_KEY = "accept_youtube_terms";
  static const String LAAT_MUSIC_INDEX_KEY = "laat_music_index";
  static const String BUBBLE_PADDING_KEY = "bubble_padding";
  static const String LIKED_SONG_IDS_KEY = "liked_song_ids_key";
  static const String LOCATION_PERMISSION_KEY = "location_permission_key";

  //* [Colors Keys]
  static const String BACKGROUND_KEY = "app_background";
  static const String BOTTOM_NAV_ICONS_KEY = "bottom_nav_icons";
  static const String BACKGROUND_TYPE_KEY = "app_background_type";
  static const String PRIMARY_COLOR_KEY = "primary_color";
  static const String BOTTOM_NAV_COLOR_KEY = "bottom_nav_color";
  static const String ACTIVE_COLOR_KEY = "active_color";
  static const String INACTIVE_COLOR_KEY = "inactive_color";
  static const String HEADER_COLOR_KEY = "header_bar_color";
  static const String BUTTON_TEXT_COLOR_KEY = "button_text_color";
  static const String BUTTON_COLOR_KEY = "button_color";
}
