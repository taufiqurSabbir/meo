import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/utils/pip_manager.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/auth/domain/entities/my_data_entity.dart';
import 'package:general/src/features/games/domain/entities/game_entity.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/charisma/bloc/charisma_bloc.dart';
import 'package:general/src/features/room/presentation/component/buttons/basic_tool/games_button.dart';
import 'package:general/src/features/room/presentation/component/room_header/exit_room/exit_dialog.dart';
import 'package:general/src/features/room/presentation/component/seat_config/seat_foreground_body.dart';
import 'package:general/src/features/room/presentation/firebase_controller.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_event.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/presentation/lucky_box/widgets/dialog_lucky_box.dart';
import 'package:general/src/features/room/presentation/music/bloc/music_bloc.dart';
import 'package:general/src/features/room/presentation/music/controller/music_controller.dart';
import 'package:general/src/features/room/presentation/youtube/bloc/youtube/youtube_bloc.dart';
import 'package:general/src/features/room/presentation/youtube/bloc/youtube/youtube_event.dart';
import 'package:general/src/features/room/presentation/youtube/youtube_controller.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/zego/zego_uikit/src/services/internal/core/core.dart';
import 'component/buttons/basic_tool/chat_button.dart';

class RoomScreen extends StatefulWidget {
  final MyDataModel userModel;
  final String roomId;
  final String ownerId;
  final bool isHost;
  final bool isLocked;
  final bool? isGame;
  final bool? isExit;
  final bool? fromDynamicLink;
  final GameDataEntity? gameDataEntity;
  final String? specialIdImage;
  final ImageColorEntity? imageColorEntity;

  const RoomScreen({
    super.key,
    required this.userModel,
    required this.isHost,
    required this.isLocked,
    required this.roomId,
    required this.ownerId,
    this.isGame,
    this.isExit,
    this.fromDynamicLink,
    this.gameDataEntity,
    this.specialIdImage,
    this.imageColorEntity,
  });

  @override
  State<RoomScreen> createState() => RoomScreenState();
}

class RoomScreenState extends State<RoomScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final List<StreamSubscription<dynamic>?> subscriptions = [];
  final giftController = GiftController();
  static Map<String, GlobalKey> seatAvatarKeys = {};
  static Map<int, String> seatAvatarIds = {};
  static int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    MainController.streamType.value = "audio";
    WidgetsBinding.instance.addObserver(this);
    PiPManager.enableAutoPiP(true);
    _initializeEssentialSubscriptions();
    _setupRoomAndUser();

    Future.delayed(Duration.zero, () => _loadSecondaryData());

    // RoomService().start(roomId: "${RoomData.instance.room.id}");
  }

  void _initializeEssentialSubscriptions() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      subscriptions
        ..add(ZegoUIKit.instance
            .getSignalingPlugin()
            .getInRoomTextMessageReceivedEventStream()
            .listen((event) {}))
        ..add(ZegoUIKit.instance
            .getInRoomCommandReceivedStream()
            .listen(onInRoomCommandReceived))
        ..add(ZegoUIKit().getUserJoinStream().listen(onUserJoined));
    });
  }

  void _setupRoomAndUser() {
    if (RoomData.instance.room.mode == '2') {
      RoomData.instance.kLayoutMode = LayoutMode.seats12;
    } else if (RoomData.instance.room.mode == '1') {
      RoomData.instance.kLayoutMode = LayoutMode.seats16;
    } else if (RoomData.instance.room.mode == "5") {
      YouTubeController.isCinemaMode.value = true;
      RoomData.instance.kLayoutMode = LayoutMode.cinemaMode;
    } else if (RoomData.instance.room.mode == "8") {
      RoomData.instance.kLayoutMode = LayoutMode.seats8;
    } else {
      RoomData.instance.kLayoutMode = LayoutMode.seats9;
    }
    RoomData.instance.inRoom = true;

    if (widget.isLocked == false) {
      di<RoomHandlerBloc>().add(
        EnterRoomEvent(
          isVip: MyDataModel.getInstance().vip1?.level ?? 0,
          roomId: widget.roomId,
          roomPassword: "",
          context,
        ),
      );
    }

    if (!LayoutPage.isKeepInRoom.value) {
      final userId = MyDataModel.getInstance().id ?? -1;
      final user = UserInRoomModel(
        name: MyDataModel.getInstance().name ?? "",
        id: userId,
        image: MyDataModel.getInstance().profile?.image ?? "",
        frame: MyDataModel.getInstance().frame ?? "",
        vipLevel: MyDataModel.getInstance().vip1?.level ?? 0,
        senderLevelImage: MyDataModel.getInstance().level?.senderImage ?? "",
        receiverLevelImage:
            MyDataModel.getInstance().level?.receiverImage ?? "",
        bio: MyDataModel.getInstance().bio ?? "",
        profileFrameId: MyDataModel.getInstance().profileFrameId ?? "",
        uuid: MyDataModel.getInstance().uuid ?? "",
        gender: MyDataModel.getInstance().profile?.gender ?? 0,
        age: MyDataModel.getInstance().profile?.age ?? 0,
        countryImage: MyDataModel.getInstance().country?.photo ?? "",
        countryName: MyDataModel.getInstance().country?.nameEn ?? "",
        numberOfFriends: MyDataModel.getInstance().numberOfFriends ?? 0,
        profileVisitors: MyDataModel.getInstance().profileVisitors ?? 0,
        numberOfFollowings: MyDataModel.getInstance().numberOfFollowings ?? 0,
        vipImage: MyDataModel.getInstance().vip1?.img1 ?? "",
        vipColor: MyDataModel.getInstance().vip1?.color ?? "",
        vipColorName: MyDataModel.getInstance().vip1?.colorName ?? "",
        bubble: MyDataModel.getInstance().bubble ?? "",
        achievementImages: MyDataModel.getInstance().achievementImages ?? [],
        userTypes: MyDataModel.getInstance().userTypes ?? [],
        wabbleId: MyDataModel.getInstance().wabbleId ?? -1,
        coloredName: MyDataModel.getInstance().imageColorEntity?.color ?? "",
        idImage: MyDataModel.getInstance().specialIdImage ?? '',
        imageColorEntity: MyDataModel.getInstance().imageColorEntity ??
            const ImageColorEntity(),
        specialId: MyDataModel.getInstance().specialId ?? 0,
        bubbleId: MyDataModel.getInstance().bubbleId ?? 0,
        isCountryHidden: MyDataModel.getInstance().isCountryHidden ?? false,
      );

      FirebaseController().storeUserData(userId, user);
      UsersCache().setUser(user);

      if (!RoomData.instance.unavailableSeats.value.contains(0)) {
        RoomData.instance.unavailableSeats.value.add(0);
      }
    }
  }

  void _loadSecondaryData() {
    RoomBackground.imgBackground.value =
        RoomData.instance.room.roomBackground ?? "";

    if (di<MusicAudioBloc>().state.isPlayingSong == false) {
      MusicController.volumePer.value =
          ZegoUIKit().getMediaVolumeNotifier().value;
    }
    di<MusicAudioBloc>().add(const GetMusicAudioListEvent());

    if (HiveManager().getData<bool>(
          KeysManager.ROOMS_BOX,
          KeysManager.MINIMIZE_GIFT_KEY,
        ) !=
        null) {
      RoomData.instance.minimizeGiftFamous.value = HiveManager()
          .getData<bool>(KeysManager.ROOMS_BOX, KeysManager.MINIMIZE_GIFT_KEY)!;
    }
    di<GiftBloc>().add(UpdateRoomGiftsPriceEvent(
        price: '${RoomData.instance.room.giftPrice}'));
    RoomData.instance.myCoins.value = '${widget.userModel.myStore?.coinsNew}';
    if (di<FetchGiftBloc>().state.appReqState != RequestState.loaded) {
      di<FetchGiftBloc>().add(const FetchAppGiftEvent(type: 1));
    }

    di<CharismaBloc>()
        .add(GetCharismaExtraDataEvent(roomId: widget.roomId.toString()));

    for (String element in RoomData.instance.room.admins ?? []) {
      RoomData.instance.adminsInRoom.putIfAbsent(element, () => element);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final subscription in subscriptions) {
      subscription?.cancel();
    }
    subscriptions.clear();
    di<GiftBloc>().add(
      const ShowGiftsEvent(
        pathGift: "",
        isShowGift: false,
        giftType: ShowGiftType.svga,
      ),
    );
    di<LuckyGiftWinBloc>().add(const ClearLuckyWinEvent());
    di<GiftBloc>().add(const SetVideoVisibilityEvent(isVisible: false));
    di<MusicAudioBloc>()
        .add(SetIndexSongPlayingEvent(di<MusicAudioBloc>().state.nowPlaying));
    if (LayoutPage.isKeepInRoom.value == false) {
      LuckyBoxVariables.luckyBoxMap['luckyBoxes'].clear();
      di<SetTimerLuckyBox>().remTimeSuperBox = -1;
      DialogLuckyBox.startTime = false;
    }
    super.dispose();
  }

  Future<void> onInRoomCommandReceived(
    ZegoInRoomCommandReceivedData commandData,
  ) async {
    try {
      Map<String, dynamic> result = jsonDecode(commandData.command);
      if (kDebugMode) log("zego-map =====> $result");

      final msg = result[messageContent]?[message];
      if (msg == null) return;

      switch (msg) {
        case userEntro:
          if (MyDataModel.getInstance().roomEffects?.showEntring ?? true) {
            giftController.userEntro(result, giftController.userIntroData);
          }
          break;
        case "unableToUPMicrophone":
          if (result[messageContent]["user_id"].toString() ==
              MyDataModel.getInstance().id.toString()) {
            ZegoUIKitPrebuiltLiveAudioRoomController()
                .seat
                .speaker
                .leave(showDialog: false);
          }
          break;
        case "unableToEnterRoom":
          if (result[messageContent]["user_id"].toString() ==
              MyDataModel.getInstance().id.toString()) {
            await Methods().exitFromRoom(
              RoomData.instance.room.ownerId.toString(),
              RoomData.instance.room.id!,
              navKey.currentState!.context,
              callback: () {
                LayoutPage.isKeepInRoom.value = true;
                LayoutPage.isKeepInRoom.value = false;
                Navigator.pop(navKey.currentState!.context);
              },
            );
          }
          break;
        case kicKout:
          kicKoutMember(
            result,
            RoomData.instance.durationKickout,
            widget.userModel.id.toString(),
            RoomData.instance.room.id!,
            RoomData.instance.room.ownerId.toString(),
            navKey.currentContext!,
          );
          break;
        case "banDevice":
          if (result[messageContent]["userId"].toString() ==
              MyDataModel.getInstance().id.toString()) {
            await Methods().exitFromRoom(
              RoomData.instance.room.ownerId.toString(),
              RoomData.instance.room.id!,
              navKey.currentState!.context,
            );
            HiveManager.instance
                .deleteData(KeysManager.USER_BOX, KeysManager.TOKEN_KEY);
            navKey.currentContext?.pushNamedAndRemoveUntil(
              Routes.intro,
              arguments: Methods.getLang() == "en"
                  ? "${result[messageContent]["reason_en"]} \n For ${result[messageContent]["duration"]} Hours"
                  : "${result[messageContent]["reason_ar"]} \n لمدة ${result[messageContent]["duration"]} ساعة",
            );
          }
          break;
        case showGifts:
          di<GiftBloc>().add(
            UpdateRoomGiftsPriceEvent(
              price: result[messageContent][roomGiftsPriceKey] ?? "",
            ),
          );
          if (MyDataModel.getInstance().roomEffects!.showGift!) {
            giftController.showGifts(
              result,
              widget.userModel.id.toString(),
              giftController.loadMp4Gift,
              giftController.loadAnimationGift,
              giftController.loadAlphaMp4,
              RoomData.instance.room.ownerId.toString(),
            );
          }
          break;
        case roomModeKey:
          _handleRoomModeChange(result);
          break;
        case PkController.showPk:
          showPK(this);
          break;
        case PkController.startPk:
          startPK(
            result,
            RoomData.instance.room.ownerId.toString(),
            RoomData.instance.room.id.toString(),
            context,
          );
          break;
        case PkController.hidePk:
          hidePK();
          break;
        case PkController.updatePk:
          updatePK(result);
          break;
        case PkController.closePk:
          closePKKey(result);
          break;
        case startCharisma:
          di<CharismaBloc>()
              .add(GetCharismaExtraDataEvent(roomId: widget.roomId.toString()));
          RoomData.instance.isCharismaVisible.value = true;
          break;
        case closeCharisma:
          di<CharismaBloc>().add(const InitCharismaEvent());
          RoomData.instance.isCharismaVisible.value = false;
          break;
        case updateCharisma:
          di<CharismaBloc>().add(
            UpdateCharismaEvent(
              data: List<CharismaModel>.from(
                (result[messageContent]['data'] as List)
                    .map((element) => CharismaModel.fromJson(element)),
              ),
            ),
          );
          break;
        case EmojieController.showEmojie:
          EmojieController().showingEmojie(
            userId: result[messageContent]["id_user"].toString(),
            emojieData: EmojieData(
              emojie: result[messageContent]['emoji'].toString(),
              emojieId: result[messageContent]['id'],
              length: result[messageContent]['t_length'],
            ),
            timeEmojie: result[messageContent]['t_length'],
          );
          break;
        case changeBackground:
          changeBackgroundRoom(result, RoomData.instance.roomDataUpdates);
          break;
        case removeChatKey:
          ZegoUIKit.instance.clearMessage();
          break;
        case LuckyGiftController.endLuckyGiftforReciver:
          di<LuckyGiftBannerForReciverBloc>()
              .add(const EndLuckyGiftBannerForReciverEvent());
          break;
        case LuckyGiftController.showLuckyGiftAnimation:
          di<GiftBloc>().add(UpdateRoomGiftsPriceEvent(
              price: result[messageContent]["giftPrice"]));
          final indexes = result[messageContent]["seatIndex"].cast<int>();
          final ids = <String>[];
          final selectedIndexes = <int>[];
          for (final index in indexes) {
            if (seatAvatarIds.containsKey(index)) {
              ids.add(seatAvatarIds[index] ?? '');
              selectedIndexes.add(index);
            }
          }
          di<LuckyGiftAnaimationManagerBloc>().add(
            LuckyGiftAnaimationManagerEvent(
              index: selectedIndexes,
              ids: ids,
              image: result[messageContent]["giftImage"],
              reciverName: result[messageContent]["reciver"],
              senderName: result[messageContent]["senderName"],
              senderImage: result[messageContent]["senderImage"],
              giftNum: result[messageContent]["giftNum"],
              giftPriceT: result[messageContent]["giftPriceT"],
              totalWin: result[messageContent]["totalWin"],
              fromRtm: true,
            ),
          );
          break;
        case inviteToSeat:
          inviteToSeatKey(
            result,
            MyDataModel.getInstance().id.toString(),
            widget.roomId.toString(),
            context,
          );
          break;
        case closeVideo:
          di<YoutubeBloc>().add(const InitialViewYoutubeVideoEvent());
          di<YoutubeBloc>().add(const DisposeViewYoutubeVideoEvent());
          break;
        case "youtube_url":
          YouTubeController().initYouTubeVideo(
            url: result[messageContent]['url'],
            status: result[messageContent]['status'],
          );
          break;
        case "stopVideo":
          YouTubeController().stopYouTubeVideo();
          break;
        case "playVideo":
          YouTubeController()
              .playVideo(duration: result[messageContent]['duration']);
          break;
        case "playVideoForOneUser":
          if (YouTubeController.firstVideo) {
            YouTubeController().initYouTubeVideo(
              status: result[messageContent]["status"],
              duration: result[messageContent]['duration'],
              url: result[messageContent]["url"],
            );
          }
          break;
        case "endVideo":
          YouTubeController().endVideo(context: context);
          break;
        case "cpLovelyZego":
          showCp(result[messageContent]);
          break;
        case "LRC":
          RoomData.instance.isLockedComments =
              result[messageContent]['value'] == 'true';
          break;
        case "banRoom":
          if (result[messageContent]['roomId'].toString() == widget.roomId) {
            await Methods().exitFromRoom(
              ownerId,
              int.parse(widget.roomId),
              navKey.currentContext!,
            );
            Navigator.popUntil(
                context, (route) => route.settings.name == Routes.layout);
          }
          break;
        case "isCommentsClosed":
          RoomData.instance.isCommentsClosed.value =
              result[messageContent]['value'];
          break;
        case "updateAdmins":
          RoomData.instance.adminsInRoom.clear();
          for (String element in result[messageContent]["admins"]) {
            RoomData.instance.adminsInRoom.putIfAbsent(element, () => element);
          }
          break;
        case "destroyMusic":
          di<MusicAudioBloc>().add(const DestroyMusicAudioListEvent());
          if (di<MusicAudioBloc>().state.isIPlayerMedia) {
            context.popUntilRoute(Routes.roomScreen);
          }
          break;
        case "lock_seat":
          final seatIndex = result['messageContent']['index'] as int;
          final currentMap =
              Set<int>.from(RoomData.instance.unavailableSeats.value);
          if (currentMap.contains(seatIndex)) {
            currentMap.remove(seatIndex);
          } else {
            currentMap.add(seatIndex);
          }
          RoomData.instance.unavailableSeats.value = currentMap;
          RoomData.instance.unavailableSeats.notifyListeners();
          break;
        case showLuckyBoxKey:
          showLuckyBox(result);
          break;
        case hideLuckyBoxKey:
          hideLuckyBox(result);
          break;
        case winnerLuckyBoxKey:
          pickFromLuckyBox(result, context);
          break;
        case "deletedRoom":
          await Methods().exitFromRoom(
            ownerId,
            int.parse(widget.roomId),
            navKey.currentContext!,
            callback: () {
              Navigator.popUntil(
                  context, (route) => route.settings.name == Routes.layout);
              showDialog(
                barrierDismissible: true,
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    backgroundColor: ColorManager.transparent,
                    contentPadding: EdgeInsets.zero,
                    content: AnimatedOpacity(
                      opacity: 1.0,
                      duration: const Duration(milliseconds: 500),
                      child: Container(
                        height: 50.h,
                        width: 200.w,
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color: ColorManager.redIcons,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            StringManager.roomDeleted.tr(),
                            style: const TextStyle(color: ColorManager.white),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
          break;
        case "kickVisitorOut":
          if (MyDataModel.getInstance().id.toString() ==
              result[messageContent]['visitorId'].toString()) {
            await Methods().exitFromRoom(
              ownerId,
              int.parse(widget.roomId),
              navKey.currentContext!,
              callback: () {
                Navigator.popUntil(
                    context, (route) => route.settings.name == Routes.layout);
                showDialog(
                  barrierDismissible: true,
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      backgroundColor: ColorManager.transparent,
                      contentPadding: EdgeInsets.zero,
                      content: AnimatedOpacity(
                        opacity: 1.0,
                        duration: const Duration(milliseconds: 500),
                        child: Container(
                          height: 50.h,
                          width: 200.w,
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 5.h),
                          decoration: BoxDecoration(
                            color: ColorManager.redIcons,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Text(
                              StringManager.bloc(
                                      durationKickout: result[messageContent]
                                              ['duration']
                                          .toString())
                                  .tr(),
                              style: const TextStyle(color: ColorManager.white),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          }
          break;
        case "banAdmin":
          if (MyDataModel.getInstance().id.toString() ==
              result[messageContent]['adminId'].toString()) {
            await Methods().exitFromRoom(
              ownerId,
              int.parse(widget.roomId),
              navKey.currentContext!,
              callback: () {
                Navigator.popUntil(
                    context, (route) => route.settings.name == Routes.layout);
                showDialog(
                  barrierDismissible: true,
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      backgroundColor: ColorManager.transparent,
                      contentPadding: EdgeInsets.zero,
                      content: AnimatedOpacity(
                        opacity: 1.0,
                        duration: const Duration(milliseconds: 500),
                        child: Container(
                          height: 50.h,
                          width: 200.w,
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 5.h),
                          decoration: BoxDecoration(
                            color: ColorManager.redIcons,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Text(
                              StringManager.youAreRemovedFromRoomAdmins.tr(),
                              style: const TextStyle(color: ColorManager.white),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          }
          break;
        case "roomBoomStarted":
          SuperBoomController.roomBoomLevel.value = 0;
          SuperBoomController.isSuperBoomVisible.value = false;
          Future.delayed(const Duration(milliseconds: 500), () {
            SuperBoomController.roomBoomLevel.value =
                int.parse(result[messageContent]["roomBoomLevel"].toString());
            SuperBoomController.isSuperBoomVisible.value = true;
          });
          break;
        case "roomBoomEnded":
          if ((result[messageContent]["video"]?.toString() != null) &&
              (result[messageContent]["video"]?.toString() != "")) {
            SuperBoomController.superBoomVideo.value =
                result[messageContent]['video'];
          }
          break;
        case "lucky_gift_winner":
          di<LuckyGiftWinBloc>().add(AddLuckyWinEvent(
            winTimes: result[messageContent]['winTimes'],
            winnerImage: result[messageContent]['winnerImage'],
          ));
          break;
      }
    } catch (e) {
      if (kDebugMode) log("Error parsing command: $e");
      return;
    }
  }

  void _handleRoomModeChange(Map<String, dynamic> result) async {
    if (!widget.isHost) {
      di<OnRoomBloc>().add(
        LeaveMicEvent(
          roomId: RoomData.instance.room.id.toString(),
          userId: MyDataModel.getInstance().id.toString(),
        ),
      );
    } else {
      di<OnRoomBloc>().add(
        UpMicEvent(
          roomId: RoomData.instance.room.id.toString(),
          isSwitch: true,
          userId: MyDataModel.getInstance().id.toString(),
          position: "0",
        ),
      );
    }
    GiftUser.userOnMicsForGifts.removeWhere(
      (key, value) => value.id != RoomData.instance.room.ownerId.toString(),
    );

    await Methods.setDataRooms(
      data: {
        "name": RoomData.instance.room.roomName ?? "",
        "ownerId": RoomData.instance.room.ownerId,
        "id": RoomData.instance.room.id,
        "cover": RoomData.instance.room.roomCover,
        "background": RoomData.instance.room.roomBackground,
        "mode": result[messageContent]['mode'] == "seats12"
            ? "2"
            : result[messageContent]['mode'] == "party"
                ? "1"
                : result[messageContent]['mode'] == "cinema"
                    ? "5"
                    : result[messageContent]['mode'] == "eight"
                        ? '8'
                        : "3",
        "uuid": RoomData.instance.room.uuidOwnerRoom,
        "giftPrice": RoomData.instance.room.giftPrice,
        "ownerSpecialId": RoomData.instance.room.ownerSpecialId,
        'ownerIdColors': RoomData.instance.room.ownerImageColor?.color,
      },
      id: RoomData.instance.room.id.toString(),
    );
    setState(() {
      if (result[messageContent]['mode'] == 'seats12') {
        RoomData.instance.room.mode = '2';
        RoomData.instance.kLayoutMode = LayoutMode.seats12;
      } else if (result[messageContent]['mode'] == 'party') {
        RoomData.instance.room.mode = '1';
        RoomData.instance.kLayoutMode = LayoutMode.seats16;
      } else if (result[messageContent]['mode'] == 'eight') {
        RoomData.instance.room.mode = '8';
        RoomData.instance.kLayoutMode = LayoutMode.seats8;
      } else if (result[messageContent]['mode'] == 'cinema') {
        YouTubeController.isCinemaMode.value = true;
        RoomData.instance.room.mode = "5";
        RoomData.instance.kLayoutMode = LayoutMode.cinemaMode;
      } else {
        YouTubeController.isCinemaMode.value = false;
        RoomData.instance.room.mode = '3';
        RoomData.instance.kLayoutMode = LayoutMode.seats9;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnRoomBloc, OnRoomStates>(
      bloc: di<OnRoomBloc>(),
      listener: (context, state) {
        if (state is LockMicLoadingState || state is UnLockMicLoadingState) {
          Methods.showToast(context, isLoading: true);
        }
      },
      child: BlocListener<RoomHandlerBloc, RoomHandlerStates>(
        bloc: di<RoomHandlerBloc>(),
        listener: (context, state) async {
          if (state is EnterRoomSuccesMessageState) {
            RoomBackground.imgBackground.value =
                state.room.roomBackground ?? "";
            final newLockedSeats =
                Set<int>.from(RoomData.instance.unavailableSeats.value);
            state.room.mics?.asMap().entries.forEach((entry) {
              final index = entry.key;
              if (entry.value.seatCondition == "locked") {
                newLockedSeats.add(index);
              }
            });
            RoomData.instance.unavailableSeats.value = newLockedSeats;

            setState(() {
              if (RoomData.instance.room.mode != state.room.mode) {
                if (state.room.mode == "3" || state.room.mode == "0") {
                  RoomData.instance.kLayoutMode = LayoutMode.seats9;
                } else if (state.room.mode == "1") {
                  RoomData.instance.kLayoutMode = LayoutMode.seats16;
                } else if (state.room.mode == "5") {
                  RoomData.instance.kLayoutMode = LayoutMode.cinemaMode;
                  YouTubeController.isCinemaMode.value = true;
                } else if (state.room.mode == "2") {
                  RoomData.instance.kLayoutMode = LayoutMode.seats12;
                } else if (state.room.mode == "8") {
                  RoomData.instance.kLayoutMode = LayoutMode.seats8;
                }
              }
            });

            RoomData.instance.showCp.value = state.room.cpIndexs
                    ?.map((innerList) =>
                        innerList.reduce((a, b) => a < b ? a : b))
                    .toList() ??
                [];
            RoomData.instance.isCommentsClosed.value =
                state.room.isCommentsClosed ?? false;
          }
        },
        child: ZegoUIKitPrebuiltLiveAudioRoom(
          appID: appID,
          appSign: appSign,
          fromDynamicLink: widget.fromDynamicLink,
          userID: MyDataModel.getInstance().id.toString(),
          userName: MyDataModel.getInstance().name ??
              MyDataModel.getInstance().id.toString(),
          roomID: widget.roomId,
          imageColorEntity: widget.imageColorEntity,
          specialIdImage: widget.specialIdImage,
          events: ZegoUIKitPrebuiltLiveAudioRoomEvents(
            onLeaveConfirmation: (
              ZegoLiveAudioRoomLeaveConfirmationEvent event,
              Future<bool> Function() defaultAction,
            ) async {
              showDialog(
                context: context,
                builder: (context) => Dialog(
                  backgroundColor: ColorManager.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  insetPadding: const EdgeInsets.symmetric(horizontal: 30),
                  child: ExitWidget(
                    roomData: RoomData.instance.room,
                    myDataModel: MyDataModel.getInstance(),
                  ),
                ),
              );
              return false;
            },
            seat: ZegoLiveAudioRoomSeatEvents(
              onChanged: (
                Map<int, ZegoUIKitUser> takenSeats,
                List<int> unTakenSeats,
              ) {
                GiftUser.userOnMicsForGifts.clear();
                seatAvatarKeys.clear();
                seatAvatarIds.clear();

                takenSeats.forEach((seatIndex, user) {
                  if (user.id.isEmpty) return;

                  final userId = user.id.trim();

                  GiftUser.userOnMicsForGifts[int.parse(userId)] = user;

                  seatAvatarKeys.putIfAbsent(userId, () => GlobalKey());

                  seatAvatarIds[seatIndex] = userId;
                });
                GiftUser.refreshGiftUsers.value =
                    DateTime.now().millisecondsSinceEpoch;
              },
            ),
          ),
          config: widget.isHost
              ? ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
              : ZegoUIKitPrebuiltLiveAudioRoomConfig.audience()
            ..seat.showSoundWaveInAudioMode = true
            ..turnOnMicrophoneWhenJoining = false
            ..useSpeakerWhenJoining = true
            ..pip.enableWhenBackground = true
            ..seat.hostIndexes = [0]
            ..duration.isVisible = false
            ..seat.closeWhenJoining = false
            ..seat.canAutoSwitchOnClicked = (index) {
              return false;
            }
            ..popUpMenu.seatClicked =
                ZegoLiveAudioRoomPopUpSeatClickedMenuConfig(
              hiddenMenus: [ZegoLiveAudioRoomPopupItemValue.assignCoHost],
              emptyExtendMenus: [],
              speakerExtendMenus: [
                ZegoLiveAudioRoomPopUpSeatClickedMenuInfo(
                  onClicked: (event) {
                    bottomDailog(
                      context: navKey.currentState!.context,
                      widget: UserRoomProfile(
                        userId: event.targetUser?.id ?? "",
                        roomData: RoomData.instance.room,
                      ),
                    );
                  },
                  title: StringManager.showDetails.tr(),
                ),
              ],
              hostExtendMenus: [
                ZegoLiveAudioRoomPopUpSeatClickedMenuInfo(
                  onClicked: (event) {
                    if (event.targetUser?.id != '-1') {
                      bottomDailog(
                        context: navKey.currentState!.context,
                        widget: UserRoomProfile(
                          userId: event.targetUser?.id ?? "",
                          roomData: RoomData.instance.room,
                        ),
                      );
                    }
                  },
                  title: StringManager.showDetails.tr(),
                ),
              ],
            )
            ..userAvatarUrl = MyDataModel.getInstance().profile?.image ?? ""
            ..userInRoomAttributes = {
              'fr': MyDataModel.getInstance().frame ?? "",
              'cn': MyDataModel.getInstance().vip1?.colorName ?? "",
            }
            ..topMenuBar =
                ZegoLiveAudioRoomTopMenuBarConfig(showLeaveButton: false)
            ..seat.foregroundBuilder = (context, size, user, extraInfo) {
              return SeatForeground(
                user: user,
                extraInfo: extraInfo,
                ownerId: widget.ownerId,
              );
            }
            ..seat.layout.rowConfigs =
                _rowRoomSeats(RoomData.instance.kLayoutMode)
            ..seat.openIcon = RoomData.instance.kLayoutMode ==
                    LayoutMode.cinemaMode
                ? Image.asset(AssetsManager.cinemaMic)
                : Image.asset(AssetsManager.seat, scale: 25.h, fit: BoxFit.none)
            ..seat.backgroundBuilder = (BuildContext context, Size size,
                ZegoUIKitUser? user, Map<String, dynamic> data) {
              return ValueListenableBuilder<bool>(
                valueListenable: PkController.showPK,
                builder: (context, isShowPK, _) {
                  if (RoomData.instance.kLayoutMode == LayoutMode.cinemaMode) {
                    return Container(
                      margin: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(
                            AssetsManager.cinemaSeat,
                          ),
                        ),
                      ),
                    );
                  } else {
                    return RoomData.instance.kLayoutMode == LayoutMode.seats8
                        ? Container(
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage(
                                  "assets/images/seat${data['index'] + 1}.png",
                                ),
                              ),
                            ),
                          )
                        : Container();
                  }
                },
              );
            }
            ..seat.closeIcon = Image.asset(AssetsManager.seat1)
            ..background = const BackgroundWidget()
            ..foreground = ForegroundWidget(
              giftButtonCallBack: () {
                bottomDailog(
                  context: context,
                  barrierColor: ColorManager.transparent,
                  widget: GiftScreen(
                    users: ZegoUIKit().getAllUsers(),
                    roomData: RoomData.instance.room,
                    myDataModel: widget.userModel,
                    isSingleUser: false,
                    isRoom: true,
                    userId: null,
                    userImage: null,
                    userName: null,
                  ),
                );
              },
            )
            ..seat.avatarBuilder = (context, size, user, extraInfo) {
              final attributesNotifier = user?.inRoomAttributes;
              if (attributesNotifier == null) return const SizedBox();

              return ValueListenableBuilder<ZegoUIKitUserAttributes>(
                valueListenable: attributesNotifier,
                builder: (context, attributes, _) => UserImage(
                  key: seatAvatarKeys[user?.id],
                  image: attributes['avatar'] ?? "",
                  imageSize: 60.h,
                  borderRadius: 30.radius,
                ),
              );
            }
            ..seat.avatarBuilderForPip = (context, size, user, extraInfo) {
              return UserImage(
                key: ValueKey("room_cover_${RoomData.instance.room.id ?? ''}"),
                image: RoomData.instance.room.roomCover ?? "",
                imageSize: 90.h,
                borderRadius: 100.radius,
              );
            }
            ..inRoomMessage.itemBuilder = (context, message, extraInfo) {
              return InkWell(
                onTap: () {
                  if (message.user.id != '-1') {
                    bottomDailog(
                      context: navKey.currentState!.context,
                      widget: UserRoomProfile(
                        userId: message.user.id,
                        roomData: RoomData.instance.room,
                      ),
                    );
                  }
                },
                child: MessagesView(
                  message: message,
                  userModel: widget.userModel,
                  room: RoomData.instance.room,
                ),
              );
            }
            ..inRoomMessage.height =
                RoomData.instance.kLayoutMode == LayoutMode.seats16
                    ? 300.h
                    : 320.h
            ..inRoomMessage.opacity = 0
            ..inRoomMessage.nameTextStyle = const TextStyle(
              color: ColorManager.white,
              fontWeight: FontWeight.w600,
            )
            ..bottomMenuBar = ZegoLiveAudioRoomBottomMenuBarConfig(
              maxCount: 10,
              hostButtons: [],
              hostExtendButtons: [
                const ChatButton(),
                EmoijeButton(
                    userId: widget.userModel.id.toString(),
                    roomId: RoomData.instance.room.id.toString()),
                const MicrophoneButton(),
                BasicToolButton(
                  myDataModel: widget.userModel,
                  roomId: RoomData.instance.room.id.toString(),
                  ownerId: RoomData.instance.room.ownerId.toString(),
                  isOnMic: true,
                  roomData: RoomData.instance.room,
                ),
                GiftButton(
                  users: ZegoUIKit().getAllUsers(),
                  roomData: RoomData.instance.room,
                  myDataModel: widget.userModel,
                ),
                BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
                  bloc: di<FetchUserDataBloc>(),
                  builder: (context, state) {
                    if (state.userEntity?.gameAvailable == true) {
                      return GamesButton(roomData: RoomData.instance.room);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
              audienceButtons: [],
              audienceExtendButtons: [
                const ChatButton(),
                BasicToolButton(
                  myDataModel: widget.userModel,
                  roomId: RoomData.instance.room.id.toString(),
                  ownerId: RoomData.instance.room.ownerId.toString(),
                  isOnMic: false,
                  roomData: RoomData.instance.room,
                ),
                GiftButton(
                  users: ZegoUIKit().getAllUsers(),
                  myDataModel: widget.userModel,
                  roomData: RoomData.instance.room,
                ),
                BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
                  bloc: di<FetchUserDataBloc>(),
                  builder: (context, state) {
                    if (state.userEntity?.gameAvailable == true) {
                      return GamesButton(roomData: RoomData.instance.room);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
              speakerButtons: [],
              speakerExtendButtons: [
                const ChatButton(),
                EmoijeButton(
                  userId: widget.userModel.id.toString(),
                  roomId: RoomData.instance.room.id.toString(),
                ),
                const MicrophoneButton(),
                BasicToolButton(
                  myDataModel: widget.userModel,
                  roomId: RoomData.instance.room.id.toString(),
                  ownerId: RoomData.instance.room.ownerId.toString(),
                  isOnMic: true,
                  roomData: RoomData.instance.room,
                ),
                GiftButton(
                  users: ZegoUIKit().getAllUsers(),
                  myDataModel: widget.userModel,
                  roomData: RoomData.instance.room,
                ),
                BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
                  bloc: di<FetchUserDataBloc>(),
                  builder: (context, state) {
                    if (state.userEntity?.gameAvailable != null &&
                        state.userEntity?.gameAvailable == true) {
                      return GamesButton(
                        roomData: RoomData.instance.room,
                      );
                    } else {
                      return const SizedBox.shrink();
                    }
                  },
                )
              ],
            ),
        ),
      ),
    );
  }
}

List<ZegoLiveAudioRoomLayoutRowConfig> _rowRoomSeats(LayoutMode layoutMode) {
  switch (layoutMode) {
    case LayoutMode.seats12:
      return [
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 4, alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround),
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 4, alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround),
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 4, alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround),
      ];
    case LayoutMode.seats16:
      return [
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 4, alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround),
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 4, alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround),
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 4, alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround),
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 4, alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround),
      ];
    case LayoutMode.seats9:
      return [
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 1, alignment: ZegoLiveAudioRoomLayoutAlignment.center),
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 4, alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround),
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 4, alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround),
      ];
    case LayoutMode.cinemaMode:
      return [
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 4, alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround),
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 4, alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround),
      ];
    case LayoutMode.seats8:
      return [
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 2, alignment: ZegoLiveAudioRoomLayoutAlignment.center),
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 2, alignment: ZegoLiveAudioRoomLayoutAlignment.center),
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 2, alignment: ZegoLiveAudioRoomLayoutAlignment.center),
        ZegoLiveAudioRoomLayoutRowConfig(
            count: 2, alignment: ZegoLiveAudioRoomLayoutAlignment.center),
      ];
  }
}
