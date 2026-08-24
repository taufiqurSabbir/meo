import 'dart:developer';

import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/home/data/model/my_rooms_model.dart';
import 'package:general/src/features/home/presentation/home/bloc/fetch_my_room_data_manager/fetch_my_room_data_bloc.dart';
import 'package:general/src/features/home/presentation/home/bloc/fetch_my_room_data_manager/fetch_my_room_data_event.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/start_lisve_screen/componants/audio_live_screen.dart';
import 'package:general/src/features/room_live/compnents/start_lisve_screen/componants/live_screen.dart';
import 'package:general/src/features/room_live/compnents/start_lisve_screen/widgets/live_stream_bottom_button.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class LiveStreamScreen extends StatefulWidget {
  final MyRoomsModel roomData;
  const LiveStreamScreen({super.key, required this.roomData});

  @override
  LiveStreamScreenState createState() => LiveStreamScreenState();
}

class LiveStreamScreenState extends State<LiveStreamScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController(initialPage: 0);
  bool _isBottomNavEnabled = true;

  @override
  void initState() {
    WakelockPlus.enable();
    if (widget.roomData.live?.id != 0) {
      RoomData.instance.room = EnterRoomModel(
        ownerId: MyDataModel.getInstance().id,
        id: widget.roomData.live?.id,
        roomName: widget.roomData.live?.name ?? "",
        roomCover: widget.roomData.live?.cover ?? "",
        roomBackground: widget.roomData.live?.roomBackground,
        mode: widget.roomData.live?.mode.toString(),
        uuidOwnerRoom: MyDataModel.getInstance().uuid ?? "",
        giftPrice: widget.roomData.live?.giftPrice,
        ownerSpecialId: MyDataModel.getInstance().specialIdImage,
        ownerImageColor: MyDataModel.getInstance().imageColorEntity,
      );
      _initializeStreaming();
    } else {
      di<CreateRoomBloc>().add(
        CreateAudioRoomEvent(
          roomName: MyDataModel.getInstance().name ?? "",
          roomCover: null,
          password: '',
          roomIntero: "",
          roomType: "0",
          type: "live",
        ),
      );
    }

    if (widget.roomData.audio?.id == 0) {
      di<CreateRoomBloc>().add(CreatePaidRoomEvent());
    }
    MainController.isHost = true;
    super.initState();
  }

  void _initializeStreaming() {
    final zegoController = ZegoController();
    zegoController.createEngine();
    zegoController.startListenEvent(context);
  }

  void disableBottomNav() {
    setState(() => _isBottomNavEnabled = false);
  }

  void enableBottomNav() {
    setState(() => _isBottomNavEnabled = true);
  }

  void _onItemTapped(int index) {
    if (_selectedIndex != index && _isBottomNavEnabled) {
      setState(() => _selectedIndex = index);
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreateRoomBloc, CreateRoomStates>(
      bloc: di<CreateRoomBloc>(),
      listener: (context, state) {
        if (state.reqState.isLoaded) {
          di<FetchMyRoomDataBloc>().add(const FetchMyRoomDataEvent());
          RoomData.instance.room = EnterRoomModel(
            ownerId: MyDataModel.getInstance().id,
            roomIntro: state.createRoomData?.roomIntro ?? "",
            id: state.createRoomData?.id,
            roomName: MyDataModel.getInstance().name ?? "",
            roomCover: MyDataModel.getInstance().profile?.image ?? "",
            roomBackground: state.createRoomData?.background ?? "",
            mode: state.createRoomData?.mode.toString() ?? '',
            uuidOwnerRoom: MyDataModel.getInstance().uuid ?? "",
            giftPrice: state.createRoomData?.giftPrice ?? "",
            ownerSpecialId: MyDataModel.getInstance().specialIdImage,
            ownerImageColor: MyDataModel.getInstance().imageColorEntity,
          );
          _initializeStreaming();
        } else if (state.reqState.isLoading) {
          // Methods.showToast(context, isLoading: true);
        } else if (state.reqState.isError) {
          // Navigator.pop(context);
          Methods.showToast(
            context,
            message: state.createRoomMsg,
            isError: true,
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        resizeToAvoidBottomInset: false,
        body: PopScope(
          canPop: false,
          onPopInvoked: (didPop) async {
            if (!didPop) {
              di<HomeBloc>()
                  .add(const ChangeCurrentIndexEvent(currentIndex: 1));
              try {
                MainController().exitChannel(
                  context: context,
                  userId: MyDataModel.getInstance().id ?? 0,
                  roomId: RoomData.instance.room.id.toString(),
                );
              } catch (e) {
                log(e.toString());
              }
              Navigator.pop(context);
            }
          },
          child: Stack(
            children: [
              PageView(
                controller: _pageController,
                onPageChanged: (index) =>
                    setState(() => _selectedIndex = index),
                children: [
                  LiveVideoScreen(
                    roomIntro: widget.roomData.live?.roomIntro ?? "",
                    roomImage: widget.roomData.live?.cover ??
                        MyDataModel.getInstance().profile?.image ??
                        "",
                  ),
                  AudioLiveScreen(
                    roomData: widget.roomData.audio,
                  ),
                ],
              ),
              LiveStreamBottomButton(
                index: _selectedIndex,
                roomData: widget.roomData,
              ),
              Positioned(
                left: 15.w,
                top: 35.h,
                child: IconButton.filled(
                  onPressed: () {
                    if (di<CreateRoomBloc>().state.image != null) {
                      di<CreateRoomBloc>().add(RemoveRoomImage());
                    }
                    di<HomeBloc>()
                        .add(const ChangeCurrentIndexEvent(currentIndex: 1));
                    try {
                      MainController().exitChannel(
                        context: context,
                        userId: MyDataModel.getInstance().id ?? 0,
                        roomId: RoomData.instance.room.id.toString(),
                      );
                    } catch (e) {
                      // error
                    }
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    padding: context.paddingZero(),
                    backgroundColor: Colors.transparent.withOpacity(0.5),
                  ),
                  icon: Icon(
                    Icons.close,
                    size: 18.5.h,
                    color: ColorManager.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.transparent,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white.withOpacity(0.5),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.videocam),
              label: StringManager.live.tr(),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.mic),
              label: StringManager.audioRoom.tr(),
            ),
          ],
        ),
      ),
    );
  }
}
