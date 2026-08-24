import 'dart:async';
import 'dart:convert';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/auth/data/model/pusher_credential_model.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/component/pk/counter_time_pk_widget.dart';
import 'package:general/src/features/room/presentation/firebase_controller.dart';
import 'package:general/src/features/room/presentation/youtube/bloc/youtube/youtube_bloc.dart';
import 'package:general/src/features/room/room.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

String appSign = "";
int appID = 0;

const String messageContent = "messageContent";
const String message = "message";
const String userEntro = "userEntro";
const String entroImgIdKey = "entroImgId";
const String userName = "userName";
const String userImge = "userImge";
const String showGifts = "showGifts";
const String sendIdKey = "send_id";
const String receiverIdKey = "receiver_id";
const String giftImgKey = "giftImg";
const String showGiftKey = "showGift";
const String isExpensive = "isExpensive";
const String plural = "plural";
const String numGift = "num_gift";
const String roomGiftsPriceKey = "gift_price";
const String roomModeKey = "roomMode";
const String changeBackground = "changeBackground";
const String startCharisma = "startCharisma";
const String updateCharisma = "updateCharisma";
const String closeCharisma = "closeCharisma";
const String imgBackgroundKey = "imgbackground";
const String roomImgKey = "roomImg";
const String roomIntroKey = "roomIntro";
const String roomNameKey = "room_name";
const String removeChatKey = "removeChat";
const String kicKout = "kickout";
const String topSendGifts = "topSendGifts";
const String ownerId = "owner_id";
const String inviteToSeat = "inviteToSeat";
const String closeVideo = 'close_video';
const String boxCoinsKey = "boxCoins";
String youtubeApiKey = "AIzaSyBMoMeZTBcuFPU97UK1L0nlf4bN4KxJkWo";
const String showLuckyBoxKey = "showluckybox";
const String hideLuckyBoxKey = "hideluckybox";
const String winnerLuckyBoxKey = "winnerLuckyBox";
const String boxIDKey = "boxId";
const String boxTypeKey = "boxType";
const String ownerBoxNameKey = "ownerBoxName";
const String ownerBoxIdKey = "ownerBoxId";

class RoomData {
  RoomData._privateConstructor();

  static final RoomData _instance = RoomData._privateConstructor();

  static RoomData get instance => _instance;

  Map<String, String> adminsInRoom = {};
  late LayoutMode kLayoutMode;
  late PusherCredentialModel pusherCredential;
  bool runningCinemaMode = false;
  ValueNotifier<bool> minimizeGiftFamous = ValueNotifier<bool>(false);
  ValueNotifier<String> myCoins = ValueNotifier<String>('');
  ValueNotifier<Set<int>> unavailableSeats = ValueNotifier<Set<int>>({0});
  Map<String, dynamic> localUsersInRoom = {};
  String differentCommentKey = "";
  Map<String, dynamic> durationKickout = {"durationKickout": 0};
  late EnterRoomModel room;
  AnimationController? controllerMusice;
  bool inRoom = false;
  bool isLockedComments = false;

  ValueNotifier<bool> isShowGameBanner = ValueNotifier<bool>(false);
  ValueNotifier<List<int>> showCp = ValueNotifier<List<int>>([]);
  bool isShowInvitation = false;
  ValueNotifier<bool> isError = ValueNotifier<bool>(false);
  ValueNotifier<bool> isCharismaVisible = ValueNotifier<bool>(false);
  ValueNotifier<bool> isCommentsClosed = ValueNotifier(false);

  Map<String, String> roomDataUpdates = {
    'room_intro': '',
    'room_name': '',
    'room_img': '',
    'room_type': ''
  };

  Map<String, dynamic> userGameBanner = {
    'user_image': "",
    'user_name': "",
    'uId': "",
    'coins': "",
    'game_image': "",
  };
}

Future<String> getUserCoins() async {
  final result = await RoomRemoteDataSourceImp(di()).fetchConfigKey(null);
  RoomData.instance.myCoins.value = result.data?.userCoin.toString() ?? "0";
  return result.data!.userCoin.toString();
}

void showCp(Map<String, dynamic> resulta) {
  // Parse "data" into List<List<int>> safely
  List<List<int>> outerList = (resulta["data"] as List)
      .map((inner) => (inner as List).map((e) => e as int).toList())
      .toList();

  // Extract the smallest integer from each inner list
  List<int> smallestValues = outerList.map((innerList) {
    return innerList.reduce((a, b) => a < b ? a : b);
  }).toList();

  // Apply the conditions to each smallest value
  List<int> transformedValues = smallestValues.map((s) {
    if (s <= 2) {
      return s;
    } else if (s > 2 && s <= 6) {
      if (RoomData.instance.kLayoutMode == LayoutMode.seats9 && s == 3) {
        return s;
      } else {
        return s - 1;
      }
    } else if (s > 6 && s <= 10) {
      if (RoomData.instance.kLayoutMode == LayoutMode.seats9 && s == 7) {
        return s - 1;
      } else {
        return s - 2;
      }
    } else if (s > 10 && s <= 14) {
      return s - 3;
    } else {
      return s; // Default case if S is outside the specified ranges
    }
  }).toList();

  RoomData.instance.showCp.value = transformedValues;
}

void showGameBanner(
  Map<String, dynamic> result,
  Map<String, dynamic> userGameBanner,
) {
  userGameBanner['user_image'] = result[messageContent]['uImage'].toString();
  userGameBanner['user_name'] = result[messageContent]['uName'].toString();
  userGameBanner['coins'] = result[messageContent]['coins'].toString();
  userGameBanner['game_image'] = result[messageContent]['gImage'].toString();
  userGameBanner['uId'] = result[messageContent]['uId'].toString();
  RoomData.instance.isShowGameBanner.value = true;
}

inviteToSeatKey(Map<String, dynamic> result, String id, String roomId,
    BuildContext context) {
  if (result[messageContent]["id_user"] == id &&
      !RoomData.instance.isShowInvitation) {
    RoomData.instance.isShowInvitation = true;
    return showDialog(
      context: navKey.currentState!.context,
      builder: (_) => AnimatedDialog(
        title: "",
        height: 55.h,
        width: 12.w,
        titleDivider: false,
        fontSize: 18.sp,
        cancelFontSize: 19.sp,
        cancelHeight: 55.h,
        cancelWidth: 12.w,
        isHideConfirm: false,
        cancelText: StringManager.denied.tr(),
        conText: StringManager.accept.tr(),
        borderColor: ColorManager.primary,
        cancelTextColor: ColorManager.primary,
        child: Column(
          children: [
            UserImage(
              image: result[messageContent]?["user_image"] ?? "",
              imageSize: 80.w,
              borderRadius: BorderRadius.circular(40.r),
            ),
            15.hBox,
            TextWidget(
              result[messageContent]?["user_name"] ?? "",
              style: context.bodyMedium.w500.size(18),
            ),
            15.hBox,
            TextWidget(
              StringManager.invitationToMic.tr(),
              style: context.bodyMedium.w500.size(18),
            )
          ],
        ),
        onTap: () async {
          Navigator.pop(navKey.currentState!.context);
          di<OnRoomBloc>().add(
            UpMicEvent(
              roomId: roomId.toString(),
              userId: MyDataModel.getInstance().id.toString(),
              isSwitch: false,
              isForce: false,
              isUpdateOwner: false,
              isDeleteAfterOwnerLeft: false,
              position: result[messageContent]['index'].toString(),
            ),
          );
        },
      ),
    ).then((_) {
      RoomData.instance.isShowInvitation = false;
    });
  }
}

void sendZegoMap({required Map<String, dynamic> data, String? userId}) {
  Map<String, dynamic> mapZego = {"messageContent": data};
  String map = jsonEncode(mapZego);
  ZegoUIKit.instance.sendInRoomCommand(map, userId != null ? [userId] : []);
}

void changeBackgroundRoom(
  Map<String, dynamic> result,
  Map<String, String> roomDataUpdates,
) {
  RoomBackground.imgBackground.value =
      result[messageContent][imgBackgroundKey] ?? "";
  roomDataUpdates['room_img'] = result[messageContent][roomImgKey];
  roomDataUpdates['room_intro'] = result[messageContent][roomIntroKey];
  roomDataUpdates['room_name'] = result[messageContent][roomNameKey];
  roomDataUpdates['room_type'] = result[messageContent]['room_type'] ?? "";
  OwnerOfRoom.isEditRoom.value = OwnerOfRoom.isEditRoom.value + 1;
  Methods.setDataRooms(
    data: {
      "name": RoomData.instance.room.roomName ?? "",
      "ownerId": RoomData.instance.room.ownerId,
      "id": RoomData.instance.room.id,
      "cover": RoomData.instance.room.roomCover,
      "background": result[messageContent][imgBackgroundKey],
      "mode": RoomData.instance.room.mode,
      "uuid": RoomData.instance.room.uuidOwnerRoom,
      "giftPrice": RoomData.instance.room.giftPrice,
      "ownerSpecialId": RoomData.instance.room.ownerSpecialId,
      'ownerIdColors': RoomData.instance.room.ownerImageColor?.color
    },
    id: RoomData.instance.room.id.toString(),
  );
}

void kicKoutMember(
  Map<String, dynamic> result,
  Map<String, dynamic> durationKickout,
  String ownerId,
  int roomId,
  String id,
  BuildContext context,
) {
  durationKickout['durationKickout'] =
      int.parse(result[messageContent]['duration']);

  ForegroundWidget.isKick.value = true;

  Future.delayed(
    const Duration(seconds: 3),
    () async {
      await Methods().exitFromRoom(ownerId, roomId, navKey.currentContext!);
      ForegroundWidget.isKick.value = false;

      Navigator.popUntil(
        context,
        (route) {
          return route.settings.name == Routes.layout;
        },
      );
    },
  );
}

Future<Map<int, UserInRoomModel>> getUsersByIds(List<int> userIds) async {
  final Map<int, UserInRoomModel> result = {};
  final remainingIds = <int>[];

  for (final id in userIds) {
    final cachedUser = UsersCache().getUser(id);
    if (cachedUser != null) {
      result[id] = cachedUser;
    } else {
      remainingIds.add(id);
    }
  }

  if (remainingIds.isNotEmpty) {
    final fetchedUsers = await FirebaseController().getUsersData(remainingIds);

    for (var entry in fetchedUsers.entries) {
      await UsersCache().setUser(entry.value);
      result[entry.key] = entry.value;
    }

    final missingIds =
        remainingIds.where((id) => !fetchedUsers.containsKey(id)).toList();

    if (missingIds.isNotEmpty) {
      final bloc = di<FetchUserDataBloc>();

      for (int userId in missingIds) {
        final completer = Completer<void>();
        final subscription = bloc.stream.listen((state) {
          if (state.reqStateUser.isLoaded &&
              state.otherUserEntity?.id.toString() == userId.toString()) {
            completer.complete();
          }
        });

        bloc.add(FetchUserEvent(userId: userId.toString()));
        await completer.future;
        await subscription.cancel();

        final state = bloc.state;
        final data = UserInRoomModel(
          id: state.otherUserEntity?.id ?? 0,
          name: state.otherUserEntity?.name ?? '',
          image: state.otherUserEntity?.profile?.image ?? '',
          bio: state.otherUserEntity?.bio ?? '',
          uuid: state.otherUserEntity?.uuid ?? '',
          countryImage: state.otherUserEntity?.country?.photo ?? '',
          countryName: state.otherUserEntity?.country?.name ?? '',
          frame: state.otherUserEntity?.frame ?? '',
          gender: state.otherUserEntity?.profile?.gender ?? 0,
          numberOfFollowings: state.otherUserEntity?.numberOfFollowings ?? 0,
          numberOfFriends: state.otherUserEntity?.numberOfFriends ?? 0,
          profileFrameId:
              (state.otherUserEntity?.profileFrameId ?? 0).toString(),
          profileVisitors: state.otherUserEntity?.profileVisitors ?? 0,
          receiverLevelImage: state.otherUserEntity?.level?.receiverImage ?? '',
          senderLevelImage: state.otherUserEntity?.level?.senderImage ?? '',
          vipLevel: state.otherUserEntity?.vip?.level ?? 0,
          vipImage: state.otherUserEntity?.vip?.img1 ?? "",
          vipColorName: state.otherUserEntity?.vip?.colorName ?? "",
          bubbleId: state.otherUserEntity?.bubbleId ?? 0,
          bubble: state.otherUserEntity?.bubble ?? '',
          userTypes: state.otherUserEntity?.userTypes ?? [],
          idImage: state.otherUserEntity?.idImage ?? '',
          imageColorEntity: state.otherUserEntity?.imageColorEntity ??
              const ImageColorEntity(),
          specialId: state.otherUserEntity?.specialId ?? 0,
          coloredName: state.otherUserEntity?.imageColorEntity?.color ?? "",
          isCountryHidden: state.otherUserEntity?.isCountryHidden ?? false,
        );

        await UsersCache().setUser(data);
        result[userId] = data;
      }
    }
  }

  return result;
}

void onEnterRoomSuccess() {
  ZegoUIKit.instance.sendInRoomMessage(
    ZegoInRoomMessage.jsonBody(
      message: StringManager.joinedRoom((MyDataModel.getInstance().name ?? "")),
      attributes: {
        StringManager.enterRoom.tr(): StringManager.enterRoomKey.tr(),
      },
    ),
  );
  Map<String, dynamic> mapZego = {
    "messageContent": {
      "message": "userEntro",
      "wabbleId": MyDataModel.getInstance().wabbleId ?? -1,
      "entroImg": MyDataModel.getInstance().intro,
      "entroImgId": MyDataModel.getInstance().introId,
      "entroType": MyDataModel.getInstance().introType,
      'userName': MyDataModel.getInstance().name,
      'userVip': MyDataModel.getInstance().vip1?.level ?? 0,
      'userImge': MyDataModel.getInstance().profile?.image,
      'vip': ((MyDataModel.getInstance().vip1?.level ?? 0) > 0) ? true : false,
    }
  };
  String map = jsonEncode(mapZego);
  ZegoUIKit.instance.sendInRoomCommand(map, []);
  if (MyDataModel.getInstance().roomEffects?.showEntring == true) {
    GiftController().userEntro(mapZego, GiftController().userIntroData);
  }
  Future.delayed(const Duration(milliseconds: 500), () async {
    if (MyDataModel.getInstance().id == RoomData.instance.room.ownerId) {
      // [NEW]
      ZegoUIKit.instance.login(
        MyDataModel.getInstance().id.toString(),
        MyDataModel.getInstance().name.toString(),
      );
      ZegoUIKitUser zegoUIKitUser = ZegoUIKitUser(
        id: MyDataModel.getInstance().id.toString(),
        name: MyDataModel.getInstance().name.toString(),
      );
      GiftUser.userOnMicsForGifts.clear();
      GiftUser.userOnMicsForGifts.putIfAbsent(0, () => zegoUIKitUser);

      // di<OnRoomBloc>().add(
      //   UpMicEvent(
      //     roomId: RoomData.instance.room.id.toString(),
      //     position: "0",
      //     isSwitch: false,
      //     userId: MyDataModel.getInstance().id.toString(),
      //   ),
      // );
    }
  });
}

void onEnterRoomFromDynamicLink() {
  final newLockedSeats =
      Set<int>.from(RoomData.instance.unavailableSeats.value);
  RoomData.instance.room.mics?.asMap().entries.forEach((entry) {
    final index = entry.key;
    if (entry.value.seatCondition == "locked") {
      newLockedSeats.add(index);
    }
  });
  RoomData.instance.unavailableSeats.value = newLockedSeats;

  RoomData.instance.showCp.value = RoomData.instance.room.cpIndexs
          ?.map((innerList) => innerList.reduce((a, b) => a < b ? a : b))
          .toList() ??
      [];
  RoomData.instance.isCommentsClosed.value =
      RoomData.instance.room.isCommentsClosed ?? false;
  if (RoomData.instance.room.isPK == 1) {
    PkController.isPK.value = true;
    PkController.showPK.value = true;
    PkController.timeMinutePK = RoomData.instance.room.pkModel?.timeMPk ?? 0;
    PkController.timeSecondPK = RoomData.instance.room.pkModel?.timeSPk ?? 0;
    PkController.scoreTeam1 = RoomData.instance.room.pkModel?.team1Score ?? 0;
    PkController.scoreTeam2 = RoomData.instance.room.pkModel?.team2Score ?? 0;
    PkController.precantgeTeam1 =
        RoomData.instance.room.pkModel?.percentageTeam1?.toDouble() ?? 0;
    PkController.precantgeTeam2 =
        RoomData.instance.room.pkModel?.percentageTeam2?.toDouble() ?? 0;
    PKWidget.pkId = RoomData.instance.room.pkModel?.pkId.toString() ?? '';
    PKWidget.isStartPK.value = true;
    PkController.updatePKNotifier.value =
        PkController.updatePKNotifier.value + 1;

    di<SetTimerPK>().start(
      navKey.currentState!.context,
      RoomData.instance.room.ownerId.toString(),
      RoomData.instance.room.id.toString(),
    );
  }
  onEnterRoomSuccess();
}

void onUserJoined(List<ZegoUIKitUser> users) async {
  if (MyDataModel.getInstance().id == RoomData.instance.room.ownerId) {
    if (users.isNotEmpty) {
      final lastUserId = users.last.id;
      if (MyDataModel.getInstance().id.toString() != lastUserId &&
          di<YoutubeBloc>().controller != null &&
          RoomData.instance.kLayoutMode == LayoutMode.cinemaMode) {
        double duration = await di<YoutubeBloc>().controller!.currentTime;
        String status = di<YoutubeBloc>().controller!.value.playerState ==
                PlayerState.playing
            ? "play"
            : "pause";
        String url = di<YoutubeBloc>().controller?.metadata.videoId ?? "";
        sendZegoMap(
          data: {
            "message": 'playVideoForOneUser',
            "url": url,
            "duration": duration,
            "status": status,
          },
          userId: lastUserId,
        );
      }
    }
  }

  final userIds =
      users.map((user) => int.tryParse(user.id)).whereType<int>().toList();

  for (final id in userIds) {
    await UsersCache().removeUser(id);
  }

  final fetchedUsers = await getUsersByIds(userIds);

  for (final entry in fetchedUsers.entries) {
    await UsersCache().setUser(entry.value);
  }
}

class UsersCache {
  static final UsersCache _instance = UsersCache._internal();

  factory UsersCache() => _instance;
  UsersCache._internal();

  UserInRoomModel? getUser(int id) {
    final rawMap = HiveManager.instance.getData<Map>(
      KeysManager.ROOM_USERS_BOX,
      id.toString(),
    );

    if (rawMap == null) return null;

    final map = Map<String, dynamic>.from(rawMap);

    return UserInRoomModel.fromMap(map);
  }

  Future<void> setUser(UserInRoomModel user) async {
    final key = user.id.toString();
    final box = await HiveManager.instance.openBox(
      KeysManager.ROOM_USERS_BOX,
    );

    if (box.containsKey(key)) {
      await box.delete(key); // explicitly remove old data
    }

    await HiveManager.instance.saveData<Map<String, dynamic>>(
      KeysManager.ROOM_USERS_BOX,
      key,
      user.toMap(),
    );
  }

  Future<void> removeUser(int id) async {
    await HiveManager.instance.deleteData(
      KeysManager.ROOM_USERS_BOX,
      id.toString(),
    );
  }
}

class RoomService {
  static final RoomService _instance = RoomService._internal();
  static const MethodChannel _channel = MethodChannel('room_service_channel');

  RoomService._internal();

  factory RoomService() => _instance;

  Future<void> start({required String roomId}) async {
    try {
      final result = await _channel.invokeMethod(
        'startRoomService',
        {
          'room_id': roomId,
          'token': Methods.getUserToken(),
          'language_code': Methods.getLang(),
        },
      );

      Methods.printLog(
        '[RoomService] ✅ Service started successfully\n'
        'Result: $result',
      );
    } on PlatformException catch (e) {
      Methods.printLog(
        '[RoomService] ❌ Failed to start service\n'
        'Error: ${e.message}\n'
        'Details: ${e.details ?? "No details"}',
      );
    }
  }

  Future<void> stop() async {
    try {
      await _channel.invokeMethod('stopRoomService');
      Methods.printLog('[RoomService] 🛑 Service stopped successfully');
    } on PlatformException catch (e) {
      Methods.printLog(
        '[RoomService] ❌ Failed to stop service\n'
        'Error: ${e.message}\n'
        'Details: ${e.details ?? "No details"}',
      );
    }
  }
}
