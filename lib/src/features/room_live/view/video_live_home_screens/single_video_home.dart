import 'dart:async';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/presentation/manager/host_timer_manager/host_timer_bloc.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/live_room_header/live_room_header.dart';
import 'package:general/src/features/room_live/compnents/messages/view/message_view.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';
import 'package:general/src/features/room_live/view/common_widgets/bottom_bar.dart';
import 'package:general/src/features/room_live/view/video_live_widgets/invited_users_view.dart';
import 'package:general/src/features/room_live/widgets/live_exit_dialog.dart';
import 'package:phone_state/phone_state.dart';
import 'package:zego_express_engine/zego_express_engine.dart';

import '../../widgets/swipeable_video_page.dart';
import '../../widgets/video_stream_widget.dart';
import '../../widgets/overlay_widgets.dart';
import '../../widgets/swip_animation_widget.dart';

class SingleVideoHome extends StatefulWidget {
  final int userID;
  final String name;
  final String userImage;
  final String ownerId;
  final bool isHost;
  final bool isLocked;
  final bool? fromDynamicLink;

  const SingleVideoHome({
    super.key,
    required this.userID,
    required this.name,
    required this.userImage,
    required this.ownerId,
    required this.isHost,
    required this.isLocked,
    this.fromDynamicLink,
  });

  @override
  State<SingleVideoHome> createState() => SingleVideoHomeState();
}

class SingleVideoHomeState extends State<SingleVideoHome>
    with SingleTickerProviderStateMixin {
  late final PageController _scrollController;
  late final List<RoomEntity> _reorderedRooms;
  StreamSubscription<PhoneState>? _phoneStateSubscription;

  String _expectedDirection = "RIGHT";
  double _dragDistance = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController = PageController();
    _initializeController();
    _setupRoom();
    _reorderedRooms = _buildReorderedRooms();
    LayoutPage.isKeepInRoom.value = false;

    // RoomService().start(roomId: "${RoomData.instance.room.id}");
  }

  void _initializeController() {
    MainController.controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      lowerBound: 0,
      upperBound: 1,
      value: 1,
    );
  }

  void _setupRoom() {
    RoomData.instance.inRoom = true;

    if (LayoutPage.isKeepInRoom.value) return;

    MainController.isHost =
        MyDataModel.getInstance().id.toString() == widget.ownerId;

    _initializeGiftUser();
    _initializeSeatAvatar();
    getUserCoins();
    _fetchGiftsIfNeeded();

    if (MainController.isHost) {
      _setupHostFeatures();
    } else {
      _setupGuestFeatures();
    }

    if (!widget.isLocked) {
      _enterRoom();
    }
  }

  void _initializeGiftUser() {
    final zegoUIKitUser = ZegoUIKitUser(
      id: RoomData.instance.room.ownerId.toString(),
      name: RoomData.instance.room.ownerName.toString(),
    );
    GiftUser.userOnMicsForGifts.putIfAbsent(
      int.parse(zegoUIKitUser.id),
      () => zegoUIKitUser,
    );
  }

  void _initializeSeatAvatar() {
    final ownerId = RoomData.instance.room.ownerId.toString();
    RoomScreenState.seatAvatarKeys.putIfAbsent(ownerId, () => GlobalKey());
    RoomScreenState.seatAvatarIds[0] = ownerId;
  }

  void _fetchGiftsIfNeeded() {
    if (di<FetchGiftBloc>().state.appReqState != RequestState.loaded) {
      di<FetchGiftBloc>().add(const FetchAppGiftEvent(type: 1));
    }
  }

  void _setupHostFeatures() {
    di<HostTimerBloc>().add(StartHostTimer());
    _initPhoneStateListener();
  }

  void _setupGuestFeatures() {
    final zegoController = ZegoController();
    zegoController.createEngine();
    zegoController.startListenEvent(context);
  }

  void _enterRoom() {
    di<RoomHandlerBloc>().add(
      EnterRoomEvent(
        isVip: 0,
        roomId: RoomData.instance.room.id.toString(),
        roomPassword: "",
        context,
      ),
    );
  }

  Future<void> _initPhoneStateListener() async {
    _phoneStateSubscription = PhoneState.stream.listen((status) async {
      final isCallStarted = status.status == PhoneStateStatus.CALL_STARTED;

      await ZegoExpressEngine.instance.enableCamera(!isCallStarted);
      await ZegoExpressEngine.instance.muteMicrophone(isCallStarted);

      MainController().sendRTM(map: {
        "action": "call_state",
        "state": isCallStarted ? "call_started" : "call_ended",
      });
    });
  }

  List<RoomEntity> _buildReorderedRooms() {
    if (MainController.isHost) {
      return [_createCurrentRoomEntity()];
    }

    final rooms = di<HomeBloc>().state.live;
    final currentRoomId = RoomData.instance.room.id;

    return [
      ...rooms.where((room) => room.id == currentRoomId),
      ...rooms.where((room) => room.id != currentRoomId),
    ];
  }

  RoomEntity _createCurrentRoomEntity() {
    final room = RoomData.instance.room;
    return RoomEntity(
      id: room.id,
      ownerId: room.ownerId,
      name: room.roomName,
      cover: room.roomCover,
      roomIntro: room.roomIntro,
      roomBackground: room.roomBackground,
      mode: room.mode,
      giftPrice: room.giftPrice?.toString(),
      uuidOwnerRoom: room.uuidOwnerRoom,
      ownerSpecialId: room.ownerSpecialId,
      ownerImageColor: room.ownerImageColor,
      isLive: room.isLive,
      ownerName: room.ownerName,
      ownerImage: room.ownerImage,
      streamType: room.streamType,
      roomRule: room.roomRule,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _phoneStateSubscription?.cancel();
    MainController.controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: _handlePopInvoked,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: ColorManager.offWhite,
        body: PageView.builder(
          controller: _scrollController,
          physics: _getScrollPhysics(),
          itemCount: _reorderedRooms.length,
          scrollDirection: Axis.vertical,
          onPageChanged: _handlePageChanged,
          itemBuilder: _buildPageItem,
        ),
      ),
    );
  }

  ScrollPhysics _getScrollPhysics() {
    return MainController.isHost ||
            MainController.invitedUsers.value
                .contains(MyDataModel.getInstance().id)
        ? const NeverScrollableScrollPhysics()
        : const BouncingScrollPhysics();
  }

  Future<void> _handlePopInvoked(bool didPop) async {
    if (didPop) return;

    if (MainController.isHost) {
      _showHostExitDialog();
    } else {
      _showGuestExitDialog();
    }
  }

  void _showHostExitDialog() {
    showDialog(
      context: navKey.currentState!.context,
      barrierDismissible: false,
      builder: (context) => AnimatedDialog(
        onTap: () async {
          di<HomeBloc>().add(const ChangeCurrentIndexEvent(currentIndex: 1));
          Methods().exitFromRoom(
            RoomData.instance.room.ownerId.toString(),
            RoomData.instance.room.id ?? 0,
            navKey.currentState!.context,
            callback: () {
              SuperBoomController.superBoomVideo.value = "";
              ShowEntroWidget.showEntro.value = null;
              Navigator.popUntil(
                navKey.currentState!.context,
                (route) => route.settings.name == Routes.layout,
              );
            },
          );
        },
        onTapCancel: () => Navigator.pop(context),
        title: StringManager.leaveRoom.tr(),
        description: StringManager.leaveRoomHint.tr(),
      ),
    );
  }

  void _showGuestExitDialog() {
    showDialog(
      context: navKey.currentState!.context,
      builder: (context) => Dialog(
        backgroundColor: ColorManager.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5.r),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 30),
        child: LiveExitDialog(
          roomData: RoomData.instance.room,
          myDataModel: MyDataModel.getInstance(),
        ),
      ),
    );
  }

  Future<void> _handlePageChanged(int index) async {
    MainController().clearData();

    await _switchRoom(index);
  }

  Future<void> _switchRoom(int index) async {
    final currentRoomId = RoomData.instance.room.id.toString();
    final newRoomId = _reorderedRooms[index].id.toString();

    try {
      await ZegoExpressEngine.instance.switchRoom(
        currentRoomId,
        newRoomId,
        config: ZegoRoomConfig.defaultConfig()..isUserStatusNotify = true,
      );

      await _switchPlayingStream(index);
      _updateRoomData(index);

      Future.delayed(const Duration(milliseconds: 500), () {
        MainController().onJoinRoom();
      });
    } catch (e) {
      Methods.printLog("Error switching room: $e");
    }
  }

  Future<void> _switchPlayingStream(int index) async {
    final playerConfig = _getPlayerConfig();
    final currentStream =
        '${RoomData.instance.room.id}_${RoomData.instance.room.ownerId}_call';
    final newStream =
        '${_reorderedRooms[index].id}_${_reorderedRooms[index].ownerId}_call';

    await ZegoExpressEngine.instance.switchPlayingStream(
      currentStream,
      newStream,
      playerConfig,
    );
  }

  ZegoPlayerConfig _getPlayerConfig() {
    final playerConfig = ZegoPlayerConfig.defaultConfig();

    switch (ZegoController.liveType) {
      case "L3":
        playerConfig.resourceMode = ZegoStreamResourceMode.OnlyL3;
        break;
      case "CDN":
        playerConfig.resourceMode = ZegoStreamResourceMode.OnlyCDN;
        break;
      default:
        playerConfig.resourceMode = ZegoStreamResourceMode.OnlyRTC;
    }

    return playerConfig;
  }

  void _updateRoomData(int index) {
    setState(() {
      RoomData.instance.room = EnterRoomModel(
        ownerId: _reorderedRooms[index].ownerId,
        id: _reorderedRooms[index].id,
        roomIntro: _reorderedRooms[index].roomIntro,
        roomName: _reorderedRooms[index].name,
        roomCover: _reorderedRooms[index].cover,
        roomRule: _reorderedRooms[index].roomRule ?? "",
        roomBackground: _reorderedRooms[index].roomBackground,
        mode: _reorderedRooms[index].mode,
        giftPrice: _reorderedRooms[index].giftPrice,
        ownerSpecialId: _reorderedRooms[index].ownerSpecialId,
        uuidOwnerRoom: _reorderedRooms[index].uuidOwnerRoom,
        ownerImageColor: _reorderedRooms[index].ownerImageColor,
      );
    });
  }

  Widget _buildPageItem(BuildContext context, int index) {
    return SwipeableVideoPage(
      expectedDirection: _expectedDirection,
      dragDistance: _dragDistance,
      onDragStart: _handleDragStart,
      onDragUpdate: _handleDragUpdate,
      onDragEnd: _handleDragEnd,
      child: Stack(
        children: [
          VideoStreamWidget(isHost: MainController.isHost),
          const PausedLiveOverlay(),
          const InitializingEngineOverlay(),
          _buildHeader(),
          _buildBottomContent(),
          const InvitedUsersView(),
          const SwipeAnimated(child: ForegroundWidget()),
        ],
      ),
    );
  }

  void _handleDragStart(DragStartDetails details) {
    _dragDistance = 0.0;
    Methods.printLog("➡️ Drag started, reset dragDistance");
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    Methods.printLog(
        "🔄 Drag update: dx=${details.delta.dx}, expected=$_expectedDirection");

    if (_shouldBlockSwipe(details.delta.dx)) {
      return;
    }

    setState(() {
      _dragDistance += details.delta.dx;
      MainController.controller?.value += details.delta.dx / 200;
      MainController.controller?.value =
          MainController.controller?.value.clamp(0.0, 1.0) ?? 0.0;
    });
  }

  bool _shouldBlockSwipe(double dx) {
    if (_expectedDirection == "LEFT" && dx > 0) {
      Methods.printLog("⛔ Right swipe blocked (expected LEFT)");
      return true;
    }
    if (_expectedDirection == "RIGHT" && dx < 0) {
      Methods.printLog("⛔ Left swipe blocked (expected RIGHT)");
      return true;
    }
    return false;
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dragDistance.abs() < 20) return;

    setState(() {
      if (_expectedDirection == "LEFT" && _dragDistance < 0) {
        MainController.controller?.animateTo(
          1.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
        _expectedDirection = "RIGHT";
      } else if (_expectedDirection == "RIGHT" && _dragDistance > 0) {
        MainController.controller?.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
        _expectedDirection = "LEFT";
      }
    });
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.only(top: 20.h),
      child: LiveRoomHeader(
        roomName: RoomData.instance.room.ownerName ?? "",
        room: RoomData.instance.room,
        myDataModel: MyDataModel.getInstance(),
        introRoom: RoomData.instance.roomDataUpdates['room_intro'] ?? '',
        roomImg: RoomData.instance.room.roomCover ??
            RoomData.instance.room.ownerImage ??
            "",
        imageColorEntity: RoomData.instance.room.ownerImageColor,
        specialIdImage: RoomData.instance.room.ownerSpecialId,
        roomType: RoomData.instance.roomDataUpdates['room_type'] ?? '',
      ),
    );
  }

  Widget _buildBottomContent() {
    return Align(
      alignment: AlignmentDirectional.bottomCenter,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwipeAnimated(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
              child: MessageView(isHost: widget.isHost),
            ),
          ),
          BottomBar(
            userId: widget.userID,
            userName: widget.name,
            userImage: widget.userImage,
            isHost: widget.isHost,
            ownerId: widget.ownerId,
            isVideo: true,
            isMultiVideo: false,
          ),
        ],
      ),
    );
  }
}
