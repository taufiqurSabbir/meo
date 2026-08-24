import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/firebase_controller.dart';
import 'package:general/src/features/room/presentation/manager/host_timer_manager/host_timer_bloc.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/messages/bloc/messages_bloc.dart';
import 'package:general/src/features/room_live/compnents/messages/bloc/messages_event.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_event.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:zego_express_engine/zego_express_engine.dart';

class MainController {
  static final MainController _instance = MainController._internal();

  factory MainController() {
    return _instance;
  }

  MainController._internal();

  static AnimationController? controller;
  static bool isHost = false;
  static bool isAutoPreview = true;
  static ValueNotifier<bool> isShowWithSlide = ValueNotifier<bool>(true);
  static String sendEmojieKey = "send_emojie_key";
  static ValueNotifier<bool> callState = ValueNotifier<bool>(false);
  static ValueNotifier<bool> isEngineInitialized = ValueNotifier<bool>(false);
  static List<int> adminsId = [];
  static ValueNotifier<bool> commentsDisabled = ValueNotifier<bool>(false);
  static ValueNotifier<String> streamType = ValueNotifier<String>('audio');
  static String type = "zego";
  static ValueNotifier<List<int>> invitedUsers = ValueNotifier<List<int>>([]);
  static ValueNotifier<Map<int, int>> invitedUsersGiftPrices =
      ValueNotifier<Map<int, int>>({});
  static ValueNotifier<List<int>> waitingInvitationUsers =
      ValueNotifier<List<int>>([]);
  static Map<int, DateTime> inviteCooldowns = {};
  static List<int> ownerMutedUsers = [];
  static ValueNotifier<Set<int>> usersInRoom = ValueNotifier<Set<int>>({});
  static ValueNotifier<Set<int>> mutedAudioUsers = ValueNotifier<Set<int>>({});
  static ValueNotifier<Set<int>> mutedVideoUsers = ValueNotifier<Set<int>>({});
  static ValueNotifier<bool> isFrontCamera = ValueNotifier<bool>(true);
  static ValueNotifier<String> roomRules = ValueNotifier<String>("");
  static Map<String, GlobalKey> seatAvatarKeys = {};

  String formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final secs = twoDigits(duration.inSeconds.remainder(60));
    return "${duration.inHours > 0 ? "${twoDigits(duration.inHours)}:" : ""}$minutes:$secs";
  }

  Future<void> sendRTM({
    required Map<String, dynamic> map,
  }) async {
    await ZegoController().sendRTM(map: map);
  }

  void sendMessage(String message, String messageType,
      {Map<String, dynamic>? data}) {
    if (MainController.streamType.value != "audio") {
      di<MessagesBloc>().add(
        AddMessage(
          text: message,
          senderName: MyDataModel.getInstance().name ?? "",
          senderImage: MyDataModel.getInstance().profile?.image ?? "",
          senderId: MyDataModel.getInstance().id ?? 0,
          data: data ?? {},
          type: messageType,
        ),
      );
    }
    Map<String, dynamic> exampleMap = {
      'action': 'message',
      'message': message,
      'data': data ?? {},
      'messageType': messageType,
      'senderName': MyDataModel.getInstance().name ?? "",
      'senderImage': MyDataModel.getInstance().profile?.image ?? "",
      'senderId': MyDataModel.getInstance().id ?? 0,
    };

    MainController().sendRTM(map: exampleMap);
  }

  void clearData() {
    MainController.invitedUsers.value.clear();
    MainController.callState.value = false;
    MainController.isFrontCamera.value = false;
    MainController.isEngineInitialized.value = false;
    MainController.isHost = false;
    ZegoController.remoteViews.value.clear();
    MainController.seatAvatarKeys.clear();
    MainController.waitingInvitationUsers.value.clear();
    MainController.ownerMutedUsers.clear();
    MainController.inviteCooldowns.clear();
    MainController.mutedAudioUsers.value.clear();
    MainController.mutedVideoUsers.value.clear();
    MainController.usersInRoom.value.clear();
    RoomScreenState.seatAvatarIds.clear();
    RoomScreenState.seatAvatarKeys.clear();
    MainController.invitedUsersGiftPrices.value.clear();
    di<MessagesBloc>().add(ClearMessages());
  }

  void exitChannel({
    required BuildContext context,
    required int userId,
    required String roomId,
  }) async {
    WakelockPlus.disable();
    di<MusicSingleLiveBloc>().add(const DestroyMusicListEvent());
    if (MainController.isHost) {
      di<HostTimerBloc>().add(StopHostTimer());
      await MainController().sendRTM(
        map: {
          "action": "host_exit",
          'room_cover': RoomData.instance.room.roomCover,
          'room_name': RoomData.instance.room.ownerName,
          'room_background': RoomData.instance.room.roomCover,
        },
      );
    } else if (MainController.invitedUsers.value.contains(userId)) {
      await MainController().sendRTM(
        map: {
          'action': 'close_invitation',
          'userId': userId,
        },
      );
    }

    clearData();

    ZegoController().logoutRoom(roomId: roomId);

    MainController.streamType.value = 'audio';
  }

  void onJoinRoom() async {
    MainController.streamType.value = 'single_live';

    if (MainController.isHost) {
      ZegoController().startPreview();
      ZegoController().startPublish();
    }

    MainController.usersInRoom.value.add(MyDataModel.getInstance().id!);
    MainController.usersInRoom.notifyListeners();

    //send enter room message ****************************** start
    MainController().sendMessage(
        "${MyDataModel.getInstance().name ?? ""} Enter The Live", 'message');
    //send enter room message ****************************** end

    //send and show entro ****************************** start
    Map<String, dynamic> mapZego = {
      "action": "userEntro",
      "messageContent": {
        "message": "userEntro",
        "wabbleId": MyDataModel.getInstance().wabbleId ?? -1,
        "entroImg": MyDataModel.getInstance().intro,
        "entroImgId": MyDataModel.getInstance().introId,
        "entroType": MyDataModel.getInstance().introType,
        'userName': MyDataModel.getInstance().name,
        'userVip': MyDataModel.getInstance().vip1?.level ?? 0,
        'userImge': MyDataModel.getInstance().profile?.image,
        'vip':
            ((MyDataModel.getInstance().vip1?.level ?? 0) > 0) ? true : false,
      }
    };
    MainController().sendRTM(map: mapZego);
    if (MyDataModel.getInstance().roomEffects?.showEntring == true) {
      GiftController().userEntro(mapZego, GiftController().userIntroData);
    }
    //send and show entro ****************************** end

    UserInRoomModel userInRoomModel = UserInRoomModel(
      name: MyDataModel.getInstance().name ?? "",
      id: MyDataModel.getInstance().id!,
      image: MyDataModel.getInstance().profile?.image ?? "",
      frame: MyDataModel.getInstance().frame ?? "",
      vipLevel: MyDataModel.getInstance().vip1?.level ?? 0,
      senderLevelImage: MyDataModel.getInstance().level?.senderImage ?? "",
      receiverLevelImage: MyDataModel.getInstance().level?.receiverImage ?? "",
      bio: MyDataModel.getInstance().bio ?? "",
      profileFrameId: MyDataModel.getInstance().profileFrameId ?? "",
      uuid: MyDataModel.getInstance().uuid ?? "",
      gender: MyDataModel.getInstance().profile?.gender ?? 0,
      countryImage: MyDataModel.getInstance().country?.photo ?? "",
      countryName: MyDataModel.getInstance().country?.nameEn ?? "",
      numberOfFriends: MyDataModel.getInstance().numberOfFriends ?? 0,
      profileVisitors: MyDataModel.getInstance().profileVisitors ?? 0,
      numberOfFollowings: MyDataModel.getInstance().numberOfFollowings ?? 0,
      vipImage: MyDataModel.getInstance().vip1?.img1 ?? "",
      bubble: MyDataModel.getInstance().bubble ?? "",
      bubbleId: MyDataModel.getInstance().bubbleId ?? 0,
      age: MyDataModel.getInstance().profile?.age ?? 0,
      vipColorName: MyDataModel.getInstance().vip1?.colorName ?? "",
    );
    await UsersCache().setUser(userInRoomModel);
    FirebaseController().startUpdatingExitAt(MyDataModel.getInstance().id!);

    await FirebaseController()
        .storeUserData(MyDataModel.getInstance().id!, userInRoomModel);
  }

  void kicKoutMember(
    Map<String, dynamic> result,
  ) {
    Future.delayed(
      const Duration(seconds: 3),
      () async {
        MainController().exitChannel(
          context: navKey.currentState!.context,
          userId: result['userId'],
          roomId: RoomData.instance.room.id.toString(),
        );
        Navigator.popUntil(
          navKey.currentState!.context,
          (route) {
            return route.settings.name == Routes.layout;
          },
        );
      },
    );
  }

  void onRemoteUserJoined({
    required int userId,
    required int remoteUid,
    required String name,
    required String userImage,
  }) async {
    if (MainController.invitedUsers.value.contains(userId)) {
      MainController().sendRTM(map: {
        "action": "accept invitation",
        "userId": userId,
        "userName": name,
        "giftPrice": MainController.invitedUsersGiftPrices.value[userId] ?? 0,
      });
    }

    await UsersCache().removeUser(remoteUid);

    final fetchedUsers = await getUsersByIds([remoteUid]);

    for (final entry in fetchedUsers.entries) {
      await UsersCache().setUser(entry.value);
    }
    MainController.usersInRoom.value.add(remoteUid);
    MainController.usersInRoom.notifyListeners();
  }

  void toggleCamera(int userId) async {
    bool isMuted = mutedVideoUsers.value.contains(userId);

    await ZegoExpressEngine.instance.enableCamera(isMuted);

    if (isMuted) {
      mutedVideoUsers.value.remove(userId);
    } else {
      mutedVideoUsers.value.add(userId);
    }
    mutedVideoUsers.notifyListeners();
  }

  void toggleMic(int userId) async {
    bool isMuted = mutedAudioUsers.value.contains(userId);
    await ZegoExpressEngine.instance.muteMicrophone(!isMuted);

    if (isMuted) {
      mutedAudioUsers.value.remove(userId);
    } else {
      mutedAudioUsers.value.add(userId);
    }
    mutedAudioUsers.notifyListeners();
  }

  void musicController(
      {required String action,
      required String songName,
      required String roomId,
      double? volume,
      Duration? position}) {
    Map<String, dynamic> exampleMap = {
      'action': 'music',
      'sub_action': action,
      'song_name': songName,
      'room_id': roomId,
      'volume': volume ?? 0.5,
      'position': Methods().durationToString(position ?? Duration.zero),
    };
    MainController().sendRTM(map: exampleMap);
  }

  void goLive(int userId, String name) {
    ZegoController().goLive(userId);

    if (!MainController.invitedUsers.value.contains(userId)) {
      MainController.invitedUsers.value.add(userId);
      ZegoUIKitUser zegoUIKitUser = ZegoUIKitUser(
        id: userId.toString(),
        name: name,
      );
      RoomScreenState.seatAvatarKeys
          .putIfAbsent(userId.toString(), () => GlobalKey());
      RoomScreenState.seatAvatarIds[GiftUser.userOnMicsForGifts.length] =
          userId.toString();

      GiftUser.userOnMicsForGifts.putIfAbsent(userId, () => zegoUIKitUser);
    }
    MainController.invitedUsers.notifyListeners();
    MainController().sendRTM(map: {
      "action": "accept invitation",
      "userId": userId,
      "userName": name,
      "giftPrice": 0,
    });
    ZegoController().setVideoConfig();
  }
}
