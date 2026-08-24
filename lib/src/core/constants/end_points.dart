import 'dart:core';
import 'dart:io';
import 'package:general/src/core/index.dart';

class EndPoints {
  const EndPoints._();

  static const domainURL = "https://chadnichok.com";
  static const baseURL = "https://chadnichok.com/api";
  static String storageURL = 'https://storage.googleapis.com/lumio-voice-chat/';

  static String iosPath = "";

  static String get localPath =>
      Platform.isIOS ? iosPath : "/data/user/0/com.lumio.chat.app/app_flutter";

  static String get privacyPolicy =>
      "https://chadnichok.com/api/privacy-policy";

  static getImage(image) {
    return image.contains('https') ? image : storageURL + image;
  }

  static String get sendBox => "$baseURL/box/send";

  static String userRooms(int userId) => "$baseURL/rooms/user/$userId";

  static String userBadges(int userId) => "$baseURL/badges/users/$userId";

  static String get getMyRooms => "$baseURL/rooms/mine";

  static String get pickUpBoxes => "$baseURL/box/pickup";

  static String get getBoxes => "$baseURL/box/list";

  static String get getSuperBombVideos => "$baseURL/boom_levels/get_videos";

  static String get getSuperBombRules => "$baseURL/super-boom-rules";

  static String getSuperBoom(String id) => "$baseURL/boom_levels/$id";

  static String addInvitationCode(String code) =>
      "$baseURL/add-code-invitation?code=$code";
  static const countries = "/countries";
  static const sendCode = "/send-code-whatsapp";
  static const register = "/auth/register";
  static const login = "/auth/login";
  static const checkPhone = "/check-phone";
  static const forgotPassword = "/auth/forget_password";
  static const addInfo = "/profile/update";
  static const deleteAccount = "/account/delete";
  static const getUserGift = "/user-gifts";
  static const getGiftImages = "/gifts/images";
  static const updateZegoAgora = "$baseURL/update-zego-agora";

  static String getAgoraToken(String roomId) =>
      "$baseURL/agora-rtc-token?channel=$roomId";

  static String getGameRoom(gameId) =>
      "$baseURL/rooms/game-rooms?game_id=$gameId";

  //moment
  static String reportMoment(
    String momentId,
    String type,
    String description,
  ) {
    return "$baseURL/moment/$momentId/report?description=$description&type=$type";
  }

  static String replaceCoverImage(
    String imageId,
  ) {
    return "$baseURL/update-user-image/$imageId";
  }

  static const yallowBanner = "$baseURL/rooms/yellow-banner";
  static const extraProfileData = "$baseURL/users/data";

  static String getMoments(String type, String page, String userId) =>
      "$baseURL/moment?type=$type&page=$page&user_id=$userId";

  static String addMomentComment(String momentId) =>
      "$baseURL/moment/$momentId/comment";

  static String deleteMomentComment(String momentId, String comment) =>
      "$baseURL/moment/$momentId/comment/$comment";

  static String deleteMoment(String momentId) => "$baseURL/moment/$momentId";

  static String getMomentComment(String momentId, String page) =>
      "$baseURL/moment/$momentId/comment?page=$page";

  static const String addMoment = "$baseURL/moment";

  static String makeMomentLikes(String momentID) =>
      "$baseURL/moment/$momentID/like";

  static String getMomentLike(String momentId, String page) {
    return "$baseURL/moment/$momentId/like?page=$page";
  }

  static const String userLevels = "$baseURL/user-levels";

  // Explore
  static const String cpRanking = "$baseURL/cp-ranking";
  static const String getTopUrl = "$baseURL/ranking";
  static const String getUserProfile = "$baseURL/profile/users";
  static const String usersPlay = "$baseURL/users/play";
  static const String stopPlay = "$baseURL/users/stop-play";
  static const String usersOnline = "$baseURL/users/online";
  static const String likeUser = "$baseURL/profile/liked";
  static const String ignoreUser = "$baseURL/profile/ignored";
  static const String getAllGamesData = "$baseURL/all-games1/v2/";

  static String getBadges(String type) => "$baseURL/achievement/$type";

  static String getMyAllBadge(String id) => "$baseURL/achievements-details/$id";
  static const String pickMyBadges = "$baseURL/user-achievement-select";

  static String getCarousel(String param, String countryId) {
    if (param == 'country') {
      return "$baseURL/home_carousels?country_id=$countryId";
    } else {
      return "$baseURL/home_carousels?display_at=$param";
    }
  }

  static const String receiveDailyPrize = "$baseURL/receive-daily-prize";
  static const String currentDayPrize = "$baseURL/current-day";
  static const String getBanner = "$baseURL/banners";

  // room
  static const String rooms = "/rooms";
  static const String zegoCredentials = "$baseURL/zego-credential";
  static const String uploadBackGround =
      "$baseURL/rooms/request-background-image";
  static const String getMyBackGround = "$baseURL/backgrounds/me";
  static const String getMyBackGroundSetting = "$baseURL/backgrounds/setting";
  static const String openGame = "$baseURL/all-games1/update-game";
  static const String removePassRoom = "$baseURL/rooms/remove_pass";
  static const String fetchAllTypesRoom = "$baseURL/room_category/types";
  static const String createRoom = "$baseURL/rooms/create";
  static const String kickoutUser = "$baseURL/rooms/kick_out_of_room";
  static const String kickMicrophone = "$baseURL/rooms/kick_microphone";

  static String upMic({required UpMicrophoneParameter upMic}) =>
      "$baseURL/rooms/up-microphone?room_id=${upMic.roomId}&user_id=${upMic.userId}&position=${upMic.position}&is_swap=${upMic.isSwitch}";
  static const String addAdmin = "$baseURL/rooms/add_admin_to_room";
  static const String removeAdmin = "$baseURL/rooms/remove_admin";
  static const String leaveMic = "$baseURL/rooms/leave-microphone";
  static const String muteMic = "$baseURL/rooms/mute_microphone";
  static const String unMuteMic = "$baseURL/rooms/unmute_microphone";
  static const String lockMic = "$baseURL/rooms/lock_microphone_place";
  static const String unlockMic = "$baseURL/rooms/unlock_microphone_place";
  static const String roomAdmins = "$baseURL/rooms/admins";
  static const String checkAdminOwner = "$baseURL/rooms/check-admin-owner";

  static String lockComments(String roomId) =>
      "$baseURL/rooms/$roomId/comment_status";

  static String fetchRooms({
    int? countryId,
    int? classId,
    int? typeId,
    String? search,
    String? filter,
    int? page,
  }) =>
      "$rooms?page=$page&country_id=${countryId ?? ''}&class_id=${classId ?? ''}&type_id=${typeId ?? ''}&search=${search ?? ''}&filter=${filter ?? ''}";

  static String fetchLiveRooms({int? page}) =>
      "$baseURL/rooms/live-rooms?page=$page";

  // search
  static String search({
    required String keyword,
    bool? isFriend,
    String? page,
  }) {
    return isFriend ?? false
        ? "$baseURL/search/user-friends?keywords=$keyword&page=$page"
        : "$baseURL/search?keywords=$keyword&page=1";
  }

  // Mall && My Bag
  static String fetchMall(int type) => "$baseURL/mall/wares?type=$type";
  static const buyMall = "$baseURL/mall/buy";
  static const sendMall = "$baseURL/mall/send";

  static String fetchMyBag(String type) =>
      "$baseURL/user_info/my_pack?type=$type";

  static String get usedMyBagItem => "$baseURL/user_info/use_pack_item";

  static String get unUsedMyBagItem => "$baseURL/user_info/takeOff";

  static String get usedMyBagSpecialId => "$baseURL/use-special-id";

  static String get buyMallSpecialID => "$baseURL/buy-special-id";
  static const sendBagItem = "$baseURL/send_pack";

  //chat
  static String fetchAppMessages(int type, int page) =>
      "$baseURL/community/notifications?type=$type&page=$page";
  static const String sendGroupMessage = "$baseURL/group-chat/send";
  static const String fetchGroupMessage = "$baseURL/group-chat";
  static const String clearMode = "$baseURL/change-room-effect";
  static const String sendMessage = "$baseURL/Chat-Message";
  static String oneUserChat = "$baseURL/Chat-room";
  static String oneUserChatRequest = "$baseURL/guest-chat";
  static String makeReact = "$baseURL/Chat-Message-React";
  static const String pinToTop = "$baseURL/Chat-PinToTop";
  static const String closeChat = "$baseURL/close-chat";

  static String userOnline(String userId) {
    return "$baseURL/user-status/$userId";
  }

  static String get sendMessageAll => "$baseURL/invite-room";

  static String removePinToTop(
    String userId,
  ) {
    return "$baseURL/Chat-PinToTop/$userId";
  }

  static String deleteMessage(
    String deleteType,
  ) {
    if (deleteType == "for_me") {
      return "$baseURL/delete-Chat-Message-ForMe";
    } else {
      return "$baseURL/delete-Chat-Message";
    }
  }

  static String updateMessage(String messageId) {
    return "$baseURL/Chat-Message/$messageId";
  }

  static String deleteChat(int userId) {
    return "$baseURL/Chat-room/$userId";
  }

  static const String sendNotificationChat =
      "$baseURL/send-notifaction-message";

  static String blockUnblock(String userId) {
    return "$baseURL/black_list/check/$userId";
  }

  ///family
  static String get familyRank => "$baseURL/families/ranking";

  static String get createFamily => "$baseURL/families/create";

  static String get joinFamily => "$baseURL/families/join";

  static String get allFamily => "$baseURL/families/all";

  static String editFamily(String id) {
    return "$baseURL/families/edit/$id";
  }

  static String showFamily(String id) {
    return "$baseURL/families/show/$id";
  }

  static const String getFamilyRoom = "$baseURL/families/getFamilyRooms";
  static const String exitFamily = "$baseURL/families/exitFamily";
  static const String familyRequest = "$baseURL/families/req_list";
  static const String familyTakeAction = "$baseURL/families/take_action";
  static const String changeusertype = "$baseURL/families/change_user_type";
  static const String getMembersFamily = "$baseURL/families/getMembersList";

  static String familyRemoveUser(String userId, String familyId) {
    return "$baseURL/families/remove_user?user_id=$userId&family_id=$familyId";
  }

  static String deleteFamily(String id) {
    return "$baseURL/families/delete/$id";
  }

  /// Agency
  static String showAgencyInformation(String month, String year, String id) =>
      "$baseURL/agencies/details/$id?month=$month&year=$year";

  static String hostsAgencyData(String month, String year, String id) =>
      "$baseURL/agencies/history/$id?month=$month&year=$year";
  static const String kickOutAgency = "$baseURL/agencies/kick-of-agency";
  static const String agencyMemberChargesHistory =
      "$baseURL/agencies/charges-history";
  static const String leaveAgency = "$baseURL/agencies/request-leave-agency";
  static const String makeUserAdmin = "$baseURL/agencies/make-user-as-operator";

  static String showAgency(int? id) {
    return id == null || id == 0
        ? "$baseURL/agencies/show"
        : "$baseURL/agencies/show?id=$id";
  }

  static const String joinToAgencies = "$baseURL/agencies/join_request";
  static const String chargeTo = "$baseURL/agencies/charge_to";

  static const String showAgencyMembers = "$baseURL/agencies/showAllusers";

  static String getHostRequests(String type) {
    return "$baseURL/salary-transaction/host-requests?type=$type";
  }

  ///charge Agency
  static const String shippingAgentsGetways = "$baseURL/payment-gateway";

  static String getShippingAgentRequests(int type) =>
      "$baseURL/salary-transaction/get-requests?type=$type";
  static const String shippingAgentRequests =
      "$baseURL/salary-transaction/action-request";
  static const String shippingAgentsCountries = "$baseURL/charge-country";
  static const String makeShippingAgentToAdminWithdrawel =
      "$baseURL/salary-transaction-agent/add-request";
  static const String chargeCoinForUser = "$baseURL/agencies/charge-agency";

  static String getChargeAgencyDetails(String type, String page) =>
      "$baseURL/agencies/charge-agent-history?type=$type&page=$page";

  static String getChargeAgency(int? id) {
    return id == null || id == 0
        ? "$baseURL/agencies/get-info"
        : "$baseURL/agencies/get-info/$id";
  }

  static const String updateChargeAgency = "$baseURL/agencies/update-info";
  static const String makeWithdrawelRequest =
      "$baseURL/salary-transaction/add-request";
  static const String getShippingAgentsFullData =
      "$baseURL/agencies/search-agent";

  static const String shippingAgentTransferConfirmAction =
      "$baseURL/salary-transaction/transfer-salary";

  static String get createAgency => "$baseURL/create-agency";

  static String get getReplaceWithDiamondData =>
      "$baseURL/exchange/list?type=0";

  static String get exchangeDiamonds => "$baseURL/exchange/make";

  static String get agencyRequestInfo => "$baseURL/agency-request-info";

  static String get cancelAgency => "$baseURL/cancel-request-createAgency";
  static const String agencyHostReport = "$baseURL/agencies/host-reports";
  static const String getOldAgenciesIWereIn = "$baseURL/agencies/old-agencies";

  static String agencySearch({required String id}) =>
      "$baseURL/agencies/filter?keyword=$id";
  static const String agencyHistory = "$baseURL/agencies/history-data-agency";

  static String agencyMember(String type) =>
      "$baseURL/agencies/show-agency-request?type=$type";
  static const String agencyRequestsAction =
      "$baseURL/agencies/actions_request";
  static const String googleCoinsHistory = "$baseURL/trxs";
  static const String chargedCoinsHistory = "$baseURL/user-charge-coins";

  static String get chargeDollarsForUser =>
      "$baseURL/agencies/charge_dollar_for_owner";

  static String updateAgencyData(String agencyId) {
    return "$baseURL/agencies/$agencyId";
  }

  static String get getSettings => "$baseURL/user-app-setting";

  static const String hostRequestAction =
      "$baseURL/salary-transaction/host-action";

  ///profile
  static const String getMyDataUrl = "$baseURL/my-data?show_counter=true";

  static String get myStore => "$baseURL/my-store";
  static const String getGoldData = "$baseURL/coins/list";

  static String showLevels(int type) => "$baseURL/levels?type=$type";
  static String getVisitors = "$baseURL/profile/visitors";

  ///settings
  static String get getVipPrev => "$baseURL/getUserHides";

  static String prevsUse(String type) => "$baseURL/hide?type=$type";

  static String prevsUnUse(String type) => "$baseURL/un_hide?type=$type";

  static String get makeProblemReport => "$baseURL/tickets/open";

  static String get boundAccount => "$baseURL/account/bind";

  static String get logOut => "$baseURL/auth/logout";

  ///fffv
  static const String relations = "$baseURL/relations";
  static const String follow = "$relations/follow";
  static const String unFollow = "$relations/un-follow";

  ///userProfile
  static const String removeBloc = "$baseURL/black_list/remove";
  static const String addBloc = "$baseURL/black_list/add";

  static String getGiftHistory(String id) => "$baseURL/my_gifts?user_id=$id";

  static String getUserIntro(String id) => "$baseURL/image-intro/$id";

  static String getUserData({
    required String userId,
    bool? isVisit,
  }) {
    if (isVisit != null) {
      return "$baseURL/users/$userId?is_visit=$isVisit";
    } else {
      return "$baseURL/users/$userId";
    }
  }

  static const String userReport = "$baseURL/relations/report_user";

  static String getUserBadges(String userId) =>
      "$baseURL/achievement/user/$userId";

  ///common
  static const String agencyBadges = "$baseURL/agency-badges";
  static const String getWabbles = "$baseURL/mall/wabbleAll";

  ///Room
  static const String enterRoom = "$baseURL/rooms/enter_room";
  static const String sendGift = "$baseURL/gifts/send";
  static const String getConfigKey = "$baseURL/config/keys-values";
  static const String configApp = "$baseURL/config/app-check";
  static const String profileFrameWares = "$baseURL/profile-frame-wares";
  static const String getRoomUsers = "$baseURL/rooms/getRoomUsers";
  static const String showPk = "$baseURL/rooms/show-pk";
  static const String startPk = "$baseURL/rooms/create-pk";
  static const String closePk = "$baseURL/rooms/close-pk";
  static const String hidePK = "$baseURL/rooms/hide-pk";
  static const String getEmojie = "$baseURL/emojis";
  static const String changeRoomMode = "$baseURL/change_room_mode";
  static const String getBcakground = "$baseURL/backgrounds";
  static const String exitRoom = "$baseURL/rooms/quit_room";
  static const String sendLuckyGift = "$baseURL/gifts/v2/send-lucky-gift-combo";
  static const String images = "$baseURL/images";
  static const String topUrlInRoom = "$baseURL/ranking/one-room";
  static const String colors = "$baseURL/colors/v2";
  static const String pusherCredentials = "$baseURL/config/settings";

  static String getGifts(int type) => "$baseURL/gifts?type=$type";

  static String blockComments(String roomId, bool value) => "$baseURL/";

  static String getRoomUpdate({required String roomId}) =>
      "$baseURL/rooms/$roomId/edit";

  static String vipList = "$baseURL/vips/list";

  static String get buyVip => "$baseURL/vips/buyVip";

  static String get sendVip => "$baseURL/vips/send-to-user";

  static String get getUserVip => "$baseURL/vips/user/list";

  static String get verifyCode => "$baseURL/auth/verify-code";

  static String getUserSupporter(String userId) =>
      "$baseURL/get-users-support?user_id=$userId";

  static String get fetchBill => "$baseURL/coin-reports";

  static const String getTopUserImage = "$baseURL/ranking/top_user_ranking";

  static const String changePassword = "$baseURL/account/reset_password";

  static String get changePhone => "$baseURL/account/change_phone";

  static String get vipUse => "$baseURL/vips/use";
  static const String blockList = "$baseURL/black_list";
  static const String blockListRoom = "$baseURL/rooms/black-list";
  static const String removeFromBlockListRoom = "$baseURL/rooms/remove-block";

  static String levelBadges(int type) => "$baseURL/levels/badges?type=$type";

  static String get getMyAccounts => "$baseURL/my-accounts";

  static String get addNewAccount => "$baseURL/add-account";

  static String get switchAccount => "$baseURL/switch-account";
  static const String getCoins = "$baseURL/coins/payment";
  static const String googlePay = "$baseURL/google-pay-purchased";
  static const String buyCoins = "$baseURL/coins/buyCoins";
  static const String bubblePadding = "$baseURL/mall/padding";

  static String inviteCode(String userId) {
    return "$baseURL/add-code-invitation?code=$userId";
  }

  static String get invitationEarn => "$baseURL/parent-statistic";

  static String get invitationUsersEarn => "$baseURL/user-earn-from-invitation";

  static String get explainInvitation => "$baseURL/explain-invitation";

  ///reels
  static String get uploadReel => "$baseURL/reals";

  static String get generateUploadLink => "/generate-upload-link";

  static String get createReels => "/reals";

  static String getReel({String? reelId, String? filter, int? page}) {
    if (reelId == null) {
      return "$baseURL/reals?filter=$filter&page=$page";
    } else {
      return "$baseURL/reals/$reelId";
    }
  }

  static String getReelUser(String? userID, String? page) {
    if (userID == null) {
      return "$baseURL/reals/user?page=$page";
    } else {
      return "$baseURL/reals/user/$userID?page=$page";
    }
  }

  static String deleteReel(
    String reelId,
  ) {
    return "$baseURL/reals/$reelId";
  }

  static String getReelComments(String reelId, int? page) {
    return "$baseURL/reals/$reelId/comment?page=$page";
  }

  static String makeReelComments(String reelId) {
    return "$baseURL/reals/$reelId/comment";
  }

  static String updateReelDescription(String reelId) {
    return "$baseURL/reals-update/$reelId";
  }

  static String makeReelLike(String reelId) {
    return "$baseURL/reals/$reelId/like";
  }

  static String getFollowingReels(
    String page,
  ) {
    return "$baseURL/reals/user-followers?page=$page";
  }

  //cp
  static const String getCpRelations = "$baseURL/cp-relations";
  static const String cpRequest = "$baseURL/make-cp-request";
  static const String cpRequestRespond = "$baseURL/respond-request";

  static String cpProfile(String userId) =>
      "$baseURL/cp-profile?user_id=$userId";
  static const String cpBySeats = "$baseURL/buy-sets";

  static const String cpRelationsLevelsGifts = "$baseURL/cp-levels-gifts";
  static const String cpRelationsSpecialFriendLevelsGifts =
      "$baseURL/cp-levels-gifts?type=friend";

  //play game room_background
  static String unsubcribeSubcribeGameChannel() =>
      'status-user-${MyDataModel.getInstance().id}'; //'status-user-'.$this->user_id

  //chat
  static String unsubcribeSubcribeChatsChannel() =>
      'user-${MyDataModel.getInstance().id}';

  static String unreadCounterIndividualChannelName() =>
      'unread-${MyDataModel.getInstance().id}';

  static String subConversationChannel(String chatId) => 'conversation-$chatId';

  static String get bannerChannelName => "gift_banner";

  static String get luckyBoxBannersChannelName => "super-lucky-box-chanel";

  static String get gamesBannersChannelName => "baishun.game.event";

  static String get luckyGiftBannersChannelName => "win.lucky.gift.event";

  static String get yallowBannersChannelName => "room.comment.event";

  static String get superBoomBannersChannelName => "end.room.boom";

  static String get closeZegoChannelName => "zego_feature";

  static String roomChannelName(int roomId) => "room.boom.rewards.$roomId";

  static const String charisma = "$baseURL/charisma/change-status";
  static const String resetCharisma = "$baseURL/charisma/reset";

  static String getCharismaExtraData({required String roomId}) =>
      "$baseURL/rooms/extra-data?room_id=$roomId";

  static String get generateUploadChatVideoLink => "/chatVideo";

  static const String searchUserAgency = "$baseURL/search-user-agency";

  static String fetchAgencyMoreInformation(
          String month, String year, String id, String page) =>
      "$baseURL/agencies/target-details/$id?month=$month&year=$year&page=$page";

  static String fetchAgencyHeros(
          String month, String year, String id, String page) =>
      "$baseURL/agencies/heroes/$id?month=$month&year=$year&page=$page";

  static String fetchAgencyAdmins(
          String month, String year, String id, String page) =>
      "$baseURL/agencies/admins/$id?month=$month&year=$year&page=$page";

  static String fetchAgencyStars(
          String month, String year, String id, String page) =>
      "$baseURL/agencies/stars/$id?month=$month&year=$year&page=$page";

  static String fetchMomentGift(int userID) =>
      "$baseURL/moments/users/$userID/gifts";

  static String sendMomentGift(String momentID) =>
      "$baseURL/moment/$momentID/gift";

  static String gamesImages(int type) => "$baseURL/images?type=2";

  static String hostsAgencyDollarsRecord(String type, String page) =>
      "$baseURL/agencies/hosts-agency-dollars-history?type=$type&page=$page";

  static String formList(String type) => "$baseURL/form-list?type=$type";

  static String get roomSettings => "/room_settings";

  static String get freeGamesImages => "/images?type=2";
  static const createMusic = "/music/create";

  static String deleteSong(int songId) => "/music/$songId/user";
  static const getMusic = "$baseURL/music/all";
  static const getMyMusic = "$baseURL/music/user";

  static String roomActivityData(int roomId) =>
      "$baseURL/room-cup/history/$roomId";

  static String countryWebViewLink(int countryId) =>
      "$baseURL/countries/$countryId/html";
  static const roomActivityWebViewLink = "$baseURL/room-cup/cup-target";
}
