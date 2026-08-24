import 'dart:developer';
import 'dart:io';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/room/room.dart';
import 'package:mime/mime.dart';
import '../../../../core/services/notification/notification_service.dart';
import '../model/extra_profile_data_model.dart';
import '../model/get_games_images_model.dart';

abstract class BaseRoomRemoteDataSource {
  Future<BaseResponse<EnterRoomModel>> enterRoom({
    required String roomId,
    String? roomPassword,
    bool? ignorePassword,
    bool? sendToZego,
  });

  Future<String> sendGifts(GiftParameter params);

  Future<BaseResponse<List<GiftsModel>>> fetchGifts(int type);

  Future<BaseResponse<SvgaDataModel>> fetchGamesImages(int type);

  Future<BaseResponse<List<GiftsModel>>> getUserGift();

  Future<BaseResponse<List<String>>> getGiftImages();

  Future<BaseResponse<GetConfigKeyModel>> fetchConfigKey(
      GetConfigKeyPram? params);

  Future<List<RoomVisitorModel>> fetchRoomUser(GetAllUserPram params);

  Future<BaseResponse<List<UserModel>>> fetchRoomBlockList(String params);

  Future<BaseResponse<String>> startPK(StartPKParameter parameter);

  Future<BaseResponse<String>> showPK(String roomId);

  Future<BaseResponse<String>> hidePK(String roomId);

  Future<BaseResponse<String>> blockComments(BlockCommentsParameter param);

  Future<BaseResponse<String>> closePK(ClosePKParameter params);

  Future<BaseResponse<List<EmojiModel>>> fetchEmoji();

  Future<String> roomMode(ChangeRoomModeParameter params);

  Future<List<BackgroundModel>> fetchBackGround();

  Future<Unit> exitRoom({required String roomId});

  Future<BaseResponse<LuckyGiftModel>> sendLuckyGift(GiftParameter params);

  Future<BaseResponse<EnterRoomModel>> updateRoom({
    required ParameterUpdate parameterUpdate,
  });

  Future<BaseResponse<UserModel>> fetchUserData({
    required String userId,
    bool? isVisit,
  });

  Future<BaseResponse<RankingModel>> fetchTopInRoom(
    TopParameterInRoom params,
  );

  Future<BaseResponse<CloseEffectModel>> clearMode(String key);

  Future<String> kickoutUser(KickOutParameter params);

  Future<String> kickMicrophone(KickOutParameter params);

  Future<String> upMicrophone(UpMicrophoneParameter params);

  Future<String> addAdminRoom(AddAdminParameter param);

  Future<String> removeAdmin(RemoveAdminParameter params);

  Future<String> removeUserFromBlockList(RemoveAdminParameter params);

  Future<List<UserModel>> adminsRoom(
      {required String ownerId, required String roomId});

  Future<String> leaveMicrophone(UpMicrophoneParameter params);

  Future<String> muteMicrophone(UpMicrophoneParameter params);

  Future<String> unmMuteMicrophone(UpMicrophoneParameter params);

  Future<String> lockMicrophone(UpMicrophoneParameter params);

  Future<String> unLockMicrophone(UpMicrophoneParameter params);

  Future<String> lockComments(LockCommentsParameter params);

  Future<String> unLockComments(LockCommentsParameter params);

  Future<String> removePasswordRoom(String roomId);

  Future<BaseResponse<String>> fetchZegoCredentials();

  Future<String> openGame(int id);

  Future<String> addRoomBackGround(File roomBackGround);

  Future<List<BackgroundModel>> getMyBackGround();

  Future<BaseResponse<BackgroundSettingModel>> getMyBackGroundSetting();

  Future<BaseResponse<Map<String, dynamic>>> startCharisma(String roomId);

  Future<BaseResponse<Map<String, dynamic>>> resetCharisma(String roomId);

  Future<BaseResponse<List<CharismaModel>>> getCharismaExtraData(
      String roomId);

  Future<BaseResponse<String>> deleteSong(int songId);

  Future<BaseResponse<String>> sendYallowBanner(String roomId, String message);

  Future<BaseResponse<bool>> checkAdminOwner(CheckAdminOwnerParam param);

  Future<BaseResponse<ExtraProfileDataModel>> fetchExtraProfileData(
      String userId);

  Future<BaseResponse<List<BubblePadding>>> fetchBubblePadding();

  Future<BaseResponse<LuckyBoxModel>> getLuckyBoxes();

  Future<BaseResponse<SendLuckyBoxModel>> sendLuckyBox(LuckyBoxParam params);

  Future<BaseResponse<PickUpLuckyBoxModel>> pickUpLuckyBox(String boxId);

  Future<BaseResponse<CreatePaidRoomModel>> getCreatePaidRoom();

  Future<BaseResponse<FreeGamesModel>> getFreeGamesImages();

  Future<BaseResponse<SuperBombModel>> getSuperBomb({required String roomId});

  Future<BaseResponse<SuberBoomVideoseModel>> getSuperBombVideos();

  Future<BaseResponse<BombRulesResponse>> getSuperBombRules();

  Future<BaseResponse<AgoraTokensModel>> getAgoraToken(String id);

  Future<BaseResponse<AppConfigModel>> getRoomCredentials();

  Future<Map<String, String>> getPreSignedUrl(File reel);

  Future<int> uploadFileToStorage(UploadSongParam param);

  Future<BaseResponse<String>> notifyBackend(UploadSongParam param);

  Future<BaseResponse<List<MusicModel>>> getMusic();

  Future<BaseResponse<List<MusicModel>>> getMyMusic();

  Future<BaseResponse<String>> getRoomActivityWebViewLink();

  Future<BaseResponse<RoomRewardModel>> getRoomActivity(int roomId);
}

class RoomRemoteDataSourceImp implements BaseRoomRemoteDataSource {
  final DioFactory _dio;

  RoomRemoteDataSourceImp(this._dio);

  @override
  Future<BaseResponse<CloseEffectModel>> clearMode(String key) async {
    final response = await _dio.post(
      EndPoints.clearMode,
      data: {"key": key},
    );

    return BaseResponse.fromJson(
      response.data,
      fromJsonT: (json) => CloseEffectModel.fromJson(json),
    );
  }

  @override
  Future<BaseResponse<EnterRoomModel>> enterRoom({
    required String roomId,
    String? roomPassword,
    bool? ignorePassword,
    bool? sendToZego,
  }) async {
    final Map<String, dynamic> body = {
      "room_pass": roomPassword,
      "room_id": roomId,
    };
    final response = await _dio.post(
      EndPoints.enterRoom,
      data: body,
    );
    return BaseResponse.fromJson(response.data,
        fromJsonT: (json) => EnterRoomModel.fromJson(json));
  }

  @override
  Future<String> sendGifts(GiftParameter params) async {
    String toUid = params.toUid;
    List<String> uniqueList = toUid.split(',').toSet().toList();
    String uniqueToUid = uniqueList.join(',');
    final body = {
      'room_id': params.roomId,
      'id': params.id,
      'toUid': uniqueToUid,
      'num': params.num,
      'to_zego': params.toZego,
      'type': params.giftType,
    };
    final response = await _dio.post(
      EndPoints.sendGift,
      data: body,
    );

    Map<String, dynamic> jsonData = response.data;

    return jsonData["message"] ?? "";
  }

  @override
  Future<BaseResponse<List<GiftsModel>>> fetchGifts(int type) async {
    final response = await _dio.get(
      EndPoints.getGifts(type),
      useCache: true,
    );

    final giftsModelList = BaseResponse<List<GiftsModel>>.fromJson(
      response.data,
      fromJsonT: (json) => (json as List<dynamic>).map((element) {
        return GiftsModel.fromJson(element);
      }).toList(),
    );

    return Future.value(giftsModelList);
  }

  @override
  Future<BaseResponse<List<GiftsModel>>> getUserGift() async {
    final response = await _dio.get(
      EndPoints.getUserGift,
      useCache: true,
    );

    final giftsModelList = BaseResponse<List<GiftsModel>>.fromJson(
      response.data,
      fromJsonT: (json) => (json as List<dynamic>)
          .map((element) => GiftsModel.fromJson(element))
          .toList(),
    );

    return Future.value(giftsModelList);
  }

  @override
  Future<BaseResponse<List<String>>> getGiftImages() async {
    final response = await _dio.get(
      EndPoints.getGiftImages,
      useCache: true,
    );

    final giftsModelList = BaseResponse<List<String>>.fromJson(
      response.data,
      fromJsonT: (json) =>
          (json as List<dynamic>).map((element) => element.toString()).toList(),
    );

    return Future.value(giftsModelList);
  }

  @override
  Future<BaseResponse<GetConfigKeyModel>> fetchConfigKey(
      GetConfigKeyPram? getConfigKeyPram) async {
    final Map<String, dynamic> body;

    if (getConfigKeyPram == null) {
      body = {'keys': [], "enable-special": 1};
    } else {
      body = {
        'keys': [getConfigKeyPram.specialBar],
        "enable-special": 1
      };
    }

    final response = await _dio.post(
      EndPoints.getConfigKey,
      data: body,
    );

    final result = GetConfigKeyModel.fromJson(response.data['data']);

    return BaseResponse.fromJson(response.data, fromJsonT: (json) => result);
  }

  @override
  Future<List<RoomVisitorModel>> fetchRoomUser(GetAllUserPram pram) async {
    final response = await _dio.post(
      EndPoints.getRoomUsers,
      data: {"owner_id": pram.ownerId, "users": pram.usersId![0]},
    );

    Map<String, dynamic> resultData = response.data;

    return List<RoomVisitorModel>.from(
        resultData['data'].map((x) => RoomVisitorModel.fromJson(x)));
  }

  @override
  Future<BaseResponse<List<UserModel>>> fetchRoomBlockList(
      String params) async {
    final response = await _dio.post(
      EndPoints.blockListRoom,
      data: {
        "room_id": params,
      },
    );

    Map<String, dynamic> resultData = response.data;

    return BaseResponse.fromJson(response.data,
        fromJsonT: (json) => List<UserModel>.from(
            resultData['data'].map((x) => UserModel.fromJson(x))));
  }

  @override
  Future<BaseResponse<String>> showPK(String roomId) async {
    final body = {
      'room_id': roomId,
    };

    final response = await _dio.post(
      EndPoints.showPk,
      data: body,
    );

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<String>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData["message"] ?? "",
    );
  }

  @override
  Future<BaseResponse<String>> startPK(StartPKParameter parameter) async {
    final body = {'room_id': parameter.roomId, 'minutes': parameter.time};

    final response = await _dio.post(
      EndPoints.startPk,
      data: body,
    );

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<String>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData['data']['pk_id'].toString(),
    );
  }

  @override
  Future<BaseResponse<String>> closePK(ClosePKParameter parameter) async {
    final body = {'room_id': parameter.roomId, 'pk_id': parameter.pkId};

    final response = await _dio.post(
      EndPoints.closePk,
      data: body,
    );

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<String>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData["message"] ?? "",
    );
  }

///////

  @override
  Future<BaseResponse<String>> blockComments(
      BlockCommentsParameter param) async {
    final response = await _dio.post(
      EndPoints.blockComments(param.roomId, param.value),
    );

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<String>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData["message"] ?? "",
    );
  }

/////

  @override
  Future<BaseResponse<String>> hidePK(String roomId) async {
    final body = {
      'room_id': roomId,
    };

    final response = await _dio.post(
      EndPoints.hidePK,
      data: body,
    );

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<String>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData["message"] ?? "",
    );
  }

  @override
  Future<BaseResponse<List<EmojiModel>>> fetchEmoji() async {
    final response = await _dio.get(
      EndPoints.getEmojie,
    );

    final usersList = BaseResponse<List<EmojiModel>>.fromJson(
      response.data,
      fromJsonT: (json) => (json as List<dynamic>)
          .map((element) => EmojiModel.fromJson(element))
          .toList(),
    );

    return Future.value(usersList);
  }

  @override
  Future<Unit> exitRoom({required String roomId}) async {
    final body = {"room_id": roomId};

    await _dio.post(
      EndPoints.exitRoom,
      data: body,
    );
    return Future.value(unit);
  }

  @override
  Future<List<BackgroundModel>> fetchBackGround() async {
    final response = await _dio.get(
      EndPoints.getBcakground,
    );

    return List<BackgroundModel>.from((response.data["data"] as List)
        .map((e) => BackgroundModel.fromJson(e)));
  }

  @override
  Future<String> roomMode(ChangeRoomModeParameter param) async {
    final body = {
      'room_id': param.roomId,
      'mode': param.mode,
      'game_id': param.gameId,
    };

    final response = await _dio.post(
      EndPoints.changeRoomMode,
      data: body,
    );

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<BaseResponse<LuckyGiftModel>> sendLuckyGift(
      GiftParameter giftParameter) async {
    final body = {
      'room_id': giftParameter.roomId,
      'id': giftParameter.id,
      'toUid': giftParameter.toUid,
      'num': giftParameter.num,
      "count": giftParameter.count,
    };

    final response = await _dio.post(
      EndPoints.sendLuckyGift,
      data: body,
    );

    final LuckyGiftModel roomData =
        LuckyGiftModel.fromJson(response.data['data']);

    return BaseResponse.fromJson(response.data, fromJsonT: (json) => roomData);
  }

  @override
  Future<BaseResponse<EnterRoomModel>> updateRoom(
      {required ParameterUpdate parameterUpdate}) async {
    FormData formData;
    if (parameterUpdate.roomCover == null) {
      formData = FormData.fromMap({
        'room_name': parameterUpdate.roomName,
        'free_mic': parameterUpdate.freeMic,
        'room_background': parameterUpdate.roomBackgroundId,
        'room_intro': parameterUpdate.roomIntro,
        'room_pass': parameterUpdate.roomPass,
        'room_type': parameterUpdate.roomType,
        'room_class': parameterUpdate.roomClass,
        'change': parameterUpdate.change,
        'type': parameterUpdate.roomVideoType,
      });
    } else {
      File file = parameterUpdate.roomCover!;
      String fileName = file.path.split('/').last;
      formData = FormData.fromMap({
        "room_cover":
            await MultipartFile.fromFile(file.path, filename: fileName),
        'room_name': parameterUpdate.roomName,
        'free_mic': parameterUpdate.freeMic,
        'room_background': parameterUpdate.roomBackgroundId,
        'room_intro': parameterUpdate.roomIntro,
        'room_pass': parameterUpdate.roomPass,
        'room_type': parameterUpdate.roomType,
        'room_class': parameterUpdate.roomClass,
        'change': parameterUpdate.change,
        'type': parameterUpdate.roomVideoType,
      });
    }
    final response = await _dio.post(
      EndPoints.getRoomUpdate(roomId: parameterUpdate.ownerId),
      data: formData,
    );

    final EnterRoomModel roomData =
        EnterRoomModel.fromJson(response.data['data']);

    return BaseResponse.fromJson(response.data, fromJsonT: (json) => roomData);
  }

  @override
  Future<BaseResponse<UserModel>> fetchUserData(
      {required String userId, bool? isVisit}) async {
    final response = await _dio.get(
      EndPoints.getUserData(
        userId: userId,
        isVisit: isVisit,
      ),
    );
    final UserModel roomData = UserModel.fromJson(response.data['data']);
    return BaseResponse.fromJson(response.data, fromJsonT: (json) => roomData);
  }

  @override
  Future<BaseResponse<RankingModel>> fetchTopInRoom(
      TopParameterInRoom params) async {
    final body = {
      'type': params.innerType,
      'class': params.date,
      'roomId': params.roomId,
    };

    final response = await _dio.post(
      EndPoints.topUrlInRoom,
      data: body,
    );

    return BaseResponse<RankingModel>.fromJson(
      response.data,
      fromJsonT: (json) => RankingModel.fromJson(json),
    );
  }

  @override
  Future<String> kickoutUser(kickOutParameter) async {
    final body = {
      'room_id': kickOutParameter.roomId,
      'user_id': kickOutParameter.userId,
      'minutes': kickOutParameter.minutes,
    };

    final response = await _dio.post(
      EndPoints.kickoutUser,
      data: body,
    );

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<String> kickMicrophone(kickOutParameter) async {
    final body = {
      'room_id': kickOutParameter.roomId,
    };

    final response = await _dio.post(
      EndPoints.kickMicrophone,
      data: body,
    );

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<String> upMicrophone(
      UpMicrophoneParameter upMicrophoneParameter) async {
    final response = await _dio.post(
      EndPoints.upMic(upMic: upMicrophoneParameter),
    );

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<String> addAdminRoom(AddAdminParameter param) async {
    final body = {'room_id': param.roomId, 'user_id': param.userId};

    final response = await _dio.post(EndPoints.addAdmin, data: body);

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<String> removeAdmin(RemoveAdminParameter parameter) async {
    final body = {'room_id': parameter.roomId, 'user_id': parameter.userId};

    final response = await _dio.post(
      EndPoints.removeAdmin,
      data: body,
    );

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<String> removeUserFromBlockList(RemoveAdminParameter parameter) async {
    final body = {'room_id': parameter.roomId, 'user_id': parameter.userId};

    final response = await _dio.post(
      EndPoints.removeFromBlockListRoom,
      data: body,
    );

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<String> leaveMicrophone(
      UpMicrophoneParameter upMicrophoneParameter) async {
    final body = {
      'room_id': upMicrophoneParameter.roomId,
      'user_id': upMicrophoneParameter.userId
    };

    final response = await _dio.post(EndPoints.leaveMic, data: body);

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<String> muteMicrophone(
      UpMicrophoneParameter upMicrophoneParameter) async {
    final body = {
      'room_id': upMicrophoneParameter.roomId,
      'position': upMicrophoneParameter.position
    };

    final response = await _dio.post(EndPoints.muteMic, data: body);

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<String> unmMuteMicrophone(
      UpMicrophoneParameter upMicrophoneParameter) async {
    final body = {
      'room_id': upMicrophoneParameter.roomId,
      'position': upMicrophoneParameter.position
    };

    final response = await _dio.post(EndPoints.unMuteMic, data: body);

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<String> lockMicrophone(
    UpMicrophoneParameter upMicrophoneParameter,
  ) async {
    final body = {
      'room_id': upMicrophoneParameter.roomId,
      'position': upMicrophoneParameter.position,
    };

    final response = await _dio.post(EndPoints.lockMic, data: body);

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<String> unLockMicrophone(
      UpMicrophoneParameter upMicrophoneParameter) async {
    final body = {
      'room_id': upMicrophoneParameter.roomId,
      'position': upMicrophoneParameter.position,
    };

    final response = await _dio.post(EndPoints.unlockMic, data: body);

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<List<UserModel>> adminsRoom(
      {required String ownerId, required String roomId}) async {
    final body = {
      'owner_id': ownerId,
      'id': roomId,
    };

    final response = await _dio.post(EndPoints.roomAdmins, data: body);

    Map<String, dynamic> jsonData = response.data;

    return List<UserModel>.from(
        jsonData["data"].map((x) => UserModel.fromJson(x)));
  }

  @override
  Future<String> removePasswordRoom(String roomId) async {
    final body = {
      'room_id': roomId,
    };
    final response = await _dio.post(
      EndPoints.removePassRoom,
      data: body,
    );
    Map<String, dynamic> jsonData = response.data;
    return jsonData['message'];
  }

  @override
  Future<BaseResponse<String>> fetchZegoCredentials() async {
    final response = await _dio.get(
      EndPoints.zegoCredentials,
    );
    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<String>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData["data"] ?? "",
    );
  }

  @override
  Future<String> openGame(int id) async {
    final body = {'game_id': id};

    final response = await _dio.post(
      EndPoints.openGame,
      data: body,
    );

    Map<String, dynamic> resultData = response.data;

    return resultData["success"].toString();
  }

  @override
  Future<String> addRoomBackGround(File roomBackGround) async {
    FormData formData;
    File file = roomBackGround;
    String fileName = file.path.split('/').last;
    formData = FormData.fromMap({
      "image": await MultipartFile.fromFile(file.path, filename: fileName),
    });

    final response = await _dio.post(
      EndPoints.uploadBackGround,
      data: formData,
    );
    final result = response.data;
    return result['message'];
  }

  @override
  Future<List<BackgroundModel>> getMyBackGround() async {
    final response = await _dio.get(
      EndPoints.getMyBackGround,
    );
    return List<BackgroundModel>.from((response.data["data"] as List)
        .map((e) => BackgroundModel.fromJson(e)));
  }

  @override
  Future<BaseResponse<BackgroundSettingModel>> getMyBackGroundSetting() async {
    final response = await _dio.get(
      EndPoints.getMyBackGroundSetting,
    );

    return BaseResponse<BackgroundSettingModel>.fromJson(response.data,
        fromJsonT: (json) => BackgroundSettingModel.fromJson(json));
  }

  @override
  Future<BaseResponse<Map<String, dynamic>>> startCharisma(
      String roomId) async {
    final body = {'room_id': roomId};
    final response = await _dio.post(EndPoints.charisma, data: body);

    return BaseResponse.fromJson(response.data, fromJsonT: (json) => json);
  }

  @override
  Future<BaseResponse<Map<String, dynamic>>> resetCharisma(
      String roomId) async {
    final body = {'room_id': roomId};

    final response = await _dio.post(EndPoints.resetCharisma, data: body);

    return BaseResponse.fromJson(response.data, fromJsonT: (json) => json);
  }

  @override
  Future<BaseResponse<List<CharismaModel>>> getCharismaExtraData(
      String roomId) async {
    final response = await _dio.get(
      EndPoints.getCharismaExtraData(roomId: roomId),
    );

    if (response.statusCode == 200 && response.data != null) {
      final boxesRaw = response.data?['data']?['boxes'];
      if (response.data?["data"]?["open_boom"] != null) {
        SuperBoomController.roomBoomLevel.value = int.parse(
            response.data?["data"]?["open_boom"]?["level"].toString() ?? "0");
        SuperBoomController.isSuperBoomVisible.value = true;
      }
      final List<dynamic> boxes = boxesRaw is List ? boxesRaw : [];
      LuckyBoxVariables.luckyBoxMap['luckyBoxes'].clear();
      LuckyBoxVariables.notifierLuckyBox.notifyListeners();
      if (boxes.isNotEmpty) {
        for (final box in boxes) {
          final boxMap = {
            messageContent: {
              boxIDKey: box['id'],
              boxCoinsKey: box['coins'],
              ownerBoxIdKey: box['user']['id'],
              ownerBoxNameKey: box['user']['name'],
              boxTypeKey: box['type'],
              'ownerBoxUId': box['user']['uuid'],
              'ownerBoxImage': box['user']['image'],
              'end_time': box['end_time'],
              'numOfBoxes': box['users_num'],
            }
          };

          showLuckyBox(boxMap);
        }
      }

      return BaseResponse.fromJson(
        response.data,
        fromJsonT: (json) => (json['charisma'] as List)
            .map((element) => CharismaModel.fromJson(element))
            .toList(),
      );
    } else {
      throw Exception("Unexpected response status: ${response.statusCode}");
    }
  }

  @override
  Future<BaseResponse<String>> sendYallowBanner(
      String roomId, String message) async {
    final response = await _dio.post(
      EndPoints.yallowBanner,
      data: {
        'room_id': roomId,
        'message': message,
      },
    );

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<String>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData['message'].toString(),
    );
  }

  @override
  Future<BaseResponse<ExtraProfileDataModel>> fetchExtraProfileData(
      String userId) async {
    final response = await _dio.get(
      EndPoints.extraProfileData,
      queryParameters: {
        'id': userId,
      },
    );

    return BaseResponse<ExtraProfileDataModel>.fromJson(
      response.data,
      fromJsonT: (json) => ExtraProfileDataModel.fromJson(json),
    );
  }

  @override
  Future<String> lockComments(
      LockCommentsParameter lockCommentsParameter) async {
    final body = {
      'status': lockCommentsParameter.status,
    };

    final response = await _dio
        .post(EndPoints.lockComments(lockCommentsParameter.roomId), data: body);

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<String> unLockComments(
      LockCommentsParameter lockCommentsParameter) async {
    final body = {
      'status': lockCommentsParameter.status,
    };

    final response = await _dio
        .post(EndPoints.lockComments(lockCommentsParameter.roomId), data: body);

    Map<String, dynamic> jsonData = response.data;

    return jsonData['message'];
  }

  @override
  Future<BaseResponse<bool>> checkAdminOwner(CheckAdminOwnerParam param) async {
    final response = await _dio.post(
      EndPoints.checkAdminOwner,
      data: {
        'room_id': param.roomId,
        'type': param.type,
      },
    );

    return BaseResponse<bool>.fromJson(
      response.data,
      fromJsonT: (json) => json,
    );
  }

  @override
  Future<BaseResponse<List<BubblePadding>>> fetchBubblePadding() async {
    final response = await _dio.get(EndPoints.bubblePadding);

    return BaseResponse<List<BubblePadding>>.fromJson(
      response.data,
      fromJsonT: (json) => (json as List<dynamic>)
          .map((element) => BubblePadding.fromJson(element))
          .toList(),
    );
  }

  @override
  Future<BaseResponse<SvgaDataModel>> fetchGamesImages(int type) async {
    final response = await _dio.get(EndPoints.gamesImages(type));

    return BaseResponse<SvgaDataModel>.fromJson(
      response.data,
      fromJsonT: (json) => SvgaDataModel.fromJason(json),
    );
  }

  @override
  Future<BaseResponse<LuckyBoxModel>> getLuckyBoxes() async {
    final response = await _dio.get(
      EndPoints.getBoxes,
    );
    return BaseResponse<LuckyBoxModel>.fromJson(
      response.data,
      fromJsonT: (json) => LuckyBoxModel.fromJson(json),
    );
  }

  @override
  Future<BaseResponse<SendLuckyBoxModel>> sendLuckyBox(
      LuckyBoxParam params) async {
    final body = {
      'box_id': params.boxId,
      'room_id': params.roomId,
      'users_num': params.quantity
    };

    final response = await _dio.post(
      EndPoints.sendBox,
      data: body,
    );

    return BaseResponse<SendLuckyBoxModel>.fromJson(
      response.data,
      fromJsonT: (json) => SendLuckyBoxModel.fromJson(json),
    );
  }

  @override
  Future<BaseResponse<PickUpLuckyBoxModel>> pickUpLuckyBox(String boxId) async {
    final body = {'bid': boxId};

    log(body.toString());

    final response = await _dio.post(
      EndPoints.pickUpBoxes,
      data: body,
    );

    log(response.toString());

    return BaseResponse<PickUpLuckyBoxModel>.fromJson(
      response.data,
      fromJsonT: (json) => PickUpLuckyBoxModel.fromJson(json),
    );
  }

  @override
  Future<BaseResponse<CreatePaidRoomModel>> getCreatePaidRoom() async {
    final response = await _dio.get(
      EndPoints.roomSettings,
    );

    return BaseResponse<CreatePaidRoomModel>.fromJson(
      response.data,
      fromJsonT: (json) => CreatePaidRoomModel.fromJson(json),
    );
  }

  @override
  Future<BaseResponse<FreeGamesModel>> getFreeGamesImages() async {
    final response = await _dio.get(
      EndPoints.freeGamesImages,
    );

    return BaseResponse<FreeGamesModel>.fromJson(
      response.data,
      fromJsonT: (json) => FreeGamesModel.fromJson(json),
    );
  }

  @override
  Future<BaseResponse<SuperBombModel>> getSuperBomb(
      {required String roomId}) async {
    final response = await _dio.get(
      EndPoints.getSuperBoom(roomId),
    );

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<SuperBombModel>.fromJson(
      response.data,
      fromJsonT: (json) => SuperBombModel.fromJson(jsonData),
    );
  }

  @override
  Future<BaseResponse<SuberBoomVideoseModel>> getSuperBombVideos() async {
    final response = await _dio.get(
      EndPoints.getSuperBombVideos,
    );

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<SuberBoomVideoseModel>.fromJson(
      response.data,
      fromJsonT: (json) => SuberBoomVideoseModel.fromJson(jsonData),
    );
  }

  @override
  Future<BaseResponse<BombRulesResponse>> getSuperBombRules() async {
    final response = await _dio.get(
      EndPoints.getSuperBombRules,
    );

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<BombRulesResponse>.fromJson(
      response.data,
      fromJsonT: (json) => BombRulesResponse.fromJson(jsonData),
    );
  }

  @override
  Future<BaseResponse<AgoraTokensModel>> getAgoraToken(String id) async {
    final response = await _dio.get(
      EndPoints.getAgoraToken(id),
    );

    final result = AgoraTokensModel.fromJson(response.data['data']);

    return BaseResponse.fromJson(response.data, fromJsonT: (json) => result);
  }

  @override
  Future<BaseResponse<AppConfigModel>> getRoomCredentials() async {
    final response = await _dio.get(
      EndPoints.updateZegoAgora,
    );
    return BaseResponse<AppConfigModel>.fromJson(
      response.data,
      fromJsonT: (json) => AppConfigModel.fromJson(json),
    );
  }

  @override
  Future<Map<String, String>> getPreSignedUrl(File reel) async {
    final String extension = reel.path.split('.').last;
    final fileName = Methods().generateRandomFileName(extension: '.$extension');
    final int fileSize = reel.lengthSync();
    final String fileType = lookupMimeType(reel.path) ?? 'unknown';

    final response = await _dio.post(
      EndPoints.generateUploadLink,
      data: {
        "name": fileName,
        "type": fileType,
        "size": fileSize,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to generate pre-signed URL');
    }

    return {
      'upload_url': response.data['upload_url'],
      'name': response.data['name'],
    };
  }

  @override
  Future<int> uploadFileToStorage(
    UploadSongParam param,
  ) async {
    final File reel = param.song!;
    final String fileType = lookupMimeType(reel.path) ?? 'unknown';
    final int fileSize = reel.lengthSync();
    final fileStream = reel.openRead();

    final response = await _dio.put(
      param.preSignedUrl!,
      data: fileStream,
      options: Options(headers: {
        'Content-Type': fileType,
        'Content-Length': fileSize.toString(),
      }, method: 'PUT'),
      onSendProgress: (int sent, int total) {
        if (total > 0) {
          final progress = (sent / total * 100).toInt();
          showProgressNotification(progress);

          if (progress == 100) {
            cancelProgressNotification();
          }
        }
      },
    );
    return response.statusCode ?? 500;
  }

  @override
  Future<BaseResponse<String>> notifyBackend(
    UploadSongParam param,
  ) async {
    final response = await _dio.post(EndPoints.createMusic,
        data: {
          "url": param.backendName,
          "user_id": MyDataModel.getInstance().id,
        },
        options: Options(method: 'POST'));

    if (response.statusCode != 200) {
      throw Exception('Failed to notify the backend');
    }

    return BaseResponse.fromJson(response.data);
  }

  @override
  Future<BaseResponse<String>> deleteSong(int songId) async {
    final response = await _dio.delete(
      EndPoints.deleteSong(songId),
    );

    return BaseResponse.fromJson(
      response.data,
    );
  }

  @override
  Future<BaseResponse<List<MusicModel>>> getMusic() async {
    final response = await _dio.get(
      EndPoints.getMusic,
    );
    return BaseResponse<List<MusicModel>>.fromJson(
      response.data,
      fromJsonT: (json) => (json as List<dynamic>)
          .map((element) => MusicModel.fromJson(element))
          .toList(),
    );
  }

  @override
  Future<BaseResponse<List<MusicModel>>> getMyMusic() async {
    final response = await _dio.get(
      EndPoints.getMyMusic,
    );
    return BaseResponse<List<MusicModel>>.fromJson(
      response.data,
      fromJsonT: (json) => (json as List<dynamic>)
          .map((element) => MusicModel.fromJson(element))
          .toList(),
    );
  }

  @override
  Future<BaseResponse<RoomRewardModel>> getRoomActivity(int roomId) async {
    final response = await _dio.get(
      EndPoints.roomActivityData(roomId),
    );
    return BaseResponse<RoomRewardModel>.fromJson(
      response.data,
      fromJsonT: (json) => RoomRewardModel.fromJson(json),
    );
  }

  @override
  Future<BaseResponse<String>> getRoomActivityWebViewLink() async {
    final response = await _dio.get(
      EndPoints.roomActivityWebViewLink,
    );
    return BaseResponse<String>.fromJson(
      response.data,
    );
  }
}
