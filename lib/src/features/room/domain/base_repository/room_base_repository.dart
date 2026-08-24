import 'dart:io';

import 'package:general/src/features/auth/data/model/close_effect_model.dart';
import 'package:general/src/features/auth/data/model/user_model.dart';
import 'package:general/src/features/games/data/model/ranking_model.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/data/model/agora_tokens_model.dart';
import 'package:general/src/features/room/data/model/background_setting_model.dart';
import 'package:general/src/features/room/data/model/boom_rules_model.dart';
import 'package:general/src/features/room/data/model/bubble_padding.dart';
import 'package:general/src/features/room/data/model/create_paid_room_model.dart';
import 'package:general/src/features/room/data/model/get_games_images_model.dart';
import 'package:general/src/features/room/data/model/free_games_model.dart';
import 'package:general/src/features/room/data/model/music_url_model.dart';
import 'package:general/src/features/room/data/model/room_activity_model.dart';
import 'package:general/src/features/room/data/model/room_credintials_model.dart';
import 'package:general/src/features/room/data/model/super_bomb_model.dart';
import 'package:general/src/features/room/room.dart';
import '../../data/model/extra_profile_data_model.dart';
import 'package:general/src/features/room/data/model/super_boom_videos_model.dart';

abstract class RoomBaseRepository {
  ResultFuture<BaseResponse<EnterRoomModel>> enterRoom(
    EnterRoomParameter parameter,
  );

  ResultFuture<BaseResponse<CloseEffectModel>> clearMode(String key);

  ResultFuture<BaseResponse<List<UserModel>>> fetchRoomBlockList(String params);
  ResultFuture<BaseResponse<String>> deleteSong(int songId);

  ResultFuture<String> sendGifts(GiftParameter giftParameter);

  ResultFuture<BaseResponse<List<GiftsModel>>> fetchGifts(int type);

  ResultFuture<BaseResponse<List<GiftsModel>>> getUserGift();

  ResultFuture<BaseResponse<List<String>>> getGiftImages();

  ResultFuture<BaseResponse<GetConfigKeyModel>> fetchConfigKey(
    GetConfigKeyPram getConfigKeyPram,
  );

  ResultFuture<BaseResponse<String>> showPK(String roomId);
  ResultFuture<BaseResponse<String>> startPK(StartPKParameter parameter);
  ResultFuture<BaseResponse<String>> hidePK(String roomId);
  ResultFuture<BaseResponse<String>> blockComments(
    BlockCommentsParameter param,
  );
  ResultFuture<BaseResponse<String>> closePK(ClosePKParameter parameter);
  ResultFuture<BaseResponse<List<EmojiModel>>> fetchEmoji();

  ResultFuture<List<BackgroundModel>> fetchBackGround();
  ResultFuture<String> roomMode(ChangeRoomModeParameter param);
  ResultFuture<Unit> exitRoom(String roomId);
  ResultFuture<BaseResponse<LuckyGiftModel>> sendLuckyGift(
    GiftParameter giftParameter,
  );
  ResultFuture<BaseResponse<EnterRoomModel>> updateRoom({
    required ParameterUpdate parameterUpdate,
  });
  ResultFuture<BaseResponse<UserModel>> fetchUserData({
    required String userId,
    bool? isVisit,
  });
  ResultFuture<BaseResponse<RankingModel>> fetchTopInRoom(
    TopParameterInRoom topParameter,
  );

  ResultFuture<String> kickOutUser(KickOutParameter kickOutParameterUc);
  ResultFuture<String> kickMicrophone(KickOutParameter kickOutParameterUc);
  ResultFuture<String> upMic(UpMicrophoneParameter upMicrophoneParameter);
  ResultFuture<String> addAdmin(AddAdminParameter param);
  ResultFuture<String> removeAdmin(RemoveAdminParameter parameter);
  ResultFuture<String> removeUserFromBlockList(RemoveAdminParameter parameter);
  ResultFuture<List<UserModel>> roomAdmins({required String ownerId, required String roomId});
  ResultFuture<String> leaveMic(UpMicrophoneParameter upMicrophoneParameter);
  ResultFuture<String> muteMic(UpMicrophoneParameter upMicrophoneParameter);
  ResultFuture<String> unMuteMic(UpMicrophoneParameter upMicrophoneParameter);
  ResultFuture<String> lockMic(UpMicrophoneParameter upMicrophoneParameter);
  ResultFuture<String> unLockMic(UpMicrophoneParameter upMicrophoneParameter);
  ResultFuture<String> lockComments(
    LockCommentsParameter lockCommentsParameter,
  );
  ResultFuture<String> unLockComments(
      LockCommentsParameter lockCommentsParameter);
  ResultFuture<String> removePassRoom(String roomId);
  ResultFuture<BaseResponse<String>> fetchZegoCredentials();
  ResultFuture<String> openGame(int id);
  ResultFuture<String> addRoomBackGround(File roomBackGround);
  ResultFuture<List<BackgroundModel>> getMyAllBackGround();
  ResultFuture<BaseResponse<BackgroundSettingModel>> getMyBackGroundSetting();
  ResultFuture<BaseResponse<Map<String, dynamic>>> startCharisma(
    String roomId,
  );
  ResultFuture<BaseResponse<Map<String, dynamic>>> resetCharisma(
    String roomId,
  );
  ResultFuture<BaseResponse<List<CharismaModel>>> getCharismaExtraData(
    String roomId,
  );
  ResultFuture<BaseResponse<String>> sendYallowBanner(
    SendPobUpPram sendPobUpPram,
  );

  ResultFuture<BaseResponse<ExtraProfileDataModel>> fetchExtraProfileData(
    String userId,
  );

  ResultFuture<BaseResponse<bool>> checkAdminOwner(CheckAdminOwnerParam param);

  ResultFuture<BaseResponse<List<BubblePadding>>> fetchBubblePadding();
  ResultFuture<BaseResponse<SvgaDataModel>> fetchGamesImages(int type);

  ResultFuture<BaseResponse<LuckyBoxModel>> getLuckyBoxes();

  ResultFuture<BaseResponse<SendLuckyBoxModel>> sendLuckyBox(
    LuckyBoxParam params,
  );

  ResultFuture<BaseResponse<PickUpLuckyBoxModel>> pickUpLuckyBox(String boxId);

  ResultFuture<BaseResponse<CreatePaidRoomModel>> getCreatePaidRoom();
  ResultFuture<BaseResponse<FreeGamesModel>> getFreeGamesImages();
  ResultFuture<BaseResponse<SuperBombModel>> getSuperBomb({
    required String roomId,
  });
  ResultFuture<BaseResponse<SuberBoomVideoseModel>> getSuperBombVideos();
  ResultFuture<BaseResponse<BombRulesResponse>> getSuperBombRules();
  ResultFuture<BaseResponse<AgoraTokensModel>> getAgoraToken(String id);
  ResultFuture<BaseResponse<AppConfigModel>> getRoomCredentials();

  ResultFuture<Map<String, String>> getPreSignedUrl(File reel);

  ResultFuture<int> uploadFileToStorage(
      UploadSongParam param,
      );

  ResultFuture<BaseResponse<String>> notifyBackend(
      UploadSongParam param,
      );

  ResultFuture<BaseResponse<List<MusicModel>>> getMusic();

  ResultFuture<BaseResponse<List<MusicModel>>> getMyMusic();
  ResultFuture<BaseResponse<RoomRewardModel>> getRoomActivity(int roomId);
  ResultFuture<BaseResponse<String>> getRoomActivityWebViewLink();

}
