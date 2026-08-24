enum RequestState { idle, loading, loaded, error, offline, empty, ban_user }

enum LanguageType { ar, en, tr, ur, hi }

enum OverlyType { error, success, warning }

enum MallOrBagType {
  gift,
  frame,
  intro,
  extra,
  emoji,
  banner,
  bubble,
  vip,
  specialId,
  profileFrame
}

enum TypeGetRooms {
  interests,
  global,
  popular,
  following,
  friends,
  lastCreate,
  follow
}

enum RankingType { daily, weekly, monthly }

enum RelationType {
  following,
  friends,
  followers,
  visitors,
  profile,
  friendsRequest,
  reels,
}

enum GenderType { none, male, female }

enum MomentType { follow, recommend, latest, myMoment }

enum ReelsType { following, forYou, myReels }

enum OtpType {
  register,
  resetPassword,
  verifyOldPhone,
  verifyNewPhone,
  passwordChange,
  bindAccount,
}

enum SavedData {
  addInfo,
  resetPassword,
}

enum TypesCache {
  gift,
  frame,
  intro,
  extra,
  emojie,
  banner,
  color,
  wabbles,
  badges,
  bubble,
  games,
  boom,
}

enum MessageState { loading, sent, sending, error, none }

enum LayoutMode { seats9, seats12, seats16, cinemaMode, seats8 }

enum ShowGiftType { svga, mp4, alpha, vap , image}

enum TypeGift { normal, lucky, spical, famous, country, event, vip, bag }

enum TypeCandy { non, luckyCandy, normalCandy }

enum CommentInRoomType {
  normal,
  game,
  dicGame,
  rpsGame,
  luckyDrawGame,
  spinGame,
  dicGameResult,
  rpsGameResult,
  luckyGiftComment,
  luckyNumGame,
}

enum MDIndicatorSize { full, normal, tiny }

enum CountdownType { daily, weekly, monthly }
enum MusicAction { play, resume, pause,repeat ,kill,volume,seekTo,playerExit}

enum TypeLuckyBox { normalBox, superBox }
