import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/home/data/model/my_rooms_model.dart';
import 'package:general/src/features/home/presentation/home/bloc/fetch_my_room_data_manager/fetch_my_room_data_bloc.dart';
import 'package:general/src/features/home/presentation/home/bloc/fetch_my_room_data_manager/fetch_my_room_data_event.dart';
import 'package:general/src/features/profile/presentation/coins/bloc/my_store_bloc/my_store_bloc.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/start_lisve_screen/start_live_main_screen.dart';
import 'package:general/src/features/room_live/compnents/start_lisve_screen/widgets/audio_top_section.dart';
import 'package:general/src/features/room_live/compnents/start_lisve_screen/widgets/live_stream_top_section.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

class LiveStreamBottomButton extends StatefulWidget {
  final int index;
  final MyRoomsModel roomData;

  const LiveStreamBottomButton({
    super.key,
    required this.index,
    required this.roomData,
  });

  @override
  State<LiveStreamBottomButton> createState() => _LiveStreamBottomButtonState();
}

class _LiveStreamBottomButtonState extends State<LiveStreamBottomButton> {
  int roomMood = 0;

  bool goLive = false;

  void _onGoLivePressed(
    BuildContext context, {
    required bool hasLive,
    required bool hasAudio,
    required MyRoom liveRoom,
    required MyRoom audioRoom,
  }) {
    goLive = true;
    switch (widget.index) {
      case 0:
        _startSingleLive(hasLive, liveRoom);
        break;
      case 1:
        _startAudioLive(hasAudio, audioRoom);
        break;

      default:
        Methods.showToast(
          context,
          message: StringManager.someThingWentWrong,
          isError: true,
        );
    }
  }

  void _startSingleLive(bool hasLive, MyRoom roomData) {
    MainController.streamType.value = 'single_live';
    if (roomData.cover == "" && di<CreateRoomBloc>().state.image == null) {
      Methods.showToast(
        context,
        message: StringManager.addLiveImage.tr(),
        isError: true,
      );
    } else {
      final parent = context.findAncestorStateOfType<LiveStreamScreenState>();
      parent?.disableBottomNav();
      if (LiveStreamTopSection.controller.text == roomData.roomIntro &&
          di<CreateRoomBloc>().state.image == null) {
        _handleRoomEntry(
          context,
          EnterRoomModel(
            ownerId: MyDataModel.getInstance().id,
            id: roomData.id,
            roomName: roomData.name,
            roomIntro: roomData.roomIntro,
            roomCover: roomData.cover,
            roomBackground: roomData.roomBackground,
            mode: roomData.mode.toString(),
            uuidOwnerRoom: MyDataModel.getInstance().uuid ?? "",
            giftPrice: roomData.giftPrice,
            ownerSpecialId: MyDataModel.getInstance().specialIdImage,
            ownerImageColor: MyDataModel.getInstance().imageColorEntity,
          ),
        );
      } else {
        if (di<CreateRoomBloc>().state.image == null) {
          di<UpdateRoomBloc>().add(
            UpdateRoomEvent(
              roomName: MyDataModel.getInstance().name,
              ownerId: MyDataModel.getInstance().id.toString(),
              roomIntro: LiveStreamTopSection.controller.text,
              roomId: roomData.id.toString(),
              roomVideoType: "live",
            ),
          );
        } else {
          di<UpdateRoomBloc>().add(
            UpdateRoomEvent(
              roomName: MyDataModel.getInstance().name,
              roomCover: di<CreateRoomBloc>().state.image,
              ownerId: MyDataModel.getInstance().id.toString(),
              roomIntro: LiveStreamTopSection.controller.text,
              roomId: roomData.id.toString(),
              roomVideoType: "live",
            ),
          );
        }
      }
    }
  }

  void _startAudioLive(bool hasAudio, MyRoom roomData) {
    MainController().exitChannel(
      context: context,
      roomId: RoomData.instance.room.id.toString(),
      userId: MyDataModel.getInstance().id!,
    );

    MainController.streamType.value = 'audio';

    final paidRoom = di<CreateRoomBloc>().state.createPaidRoomEntity;
    final userCoins = di<MyStoreBloc>().state.myStore?.coins ?? 0;
    final roomCost = int.tryParse(paidRoom?.paidRoomAmount ?? "0") ?? 0;

    if (!hasAudio && paidRoom?.isPaidRoom == true) {
      if (di<CreateRoomBloc>().state.image != null &&
          AudioTopSection.nameController.text.isNotEmpty &&
          AudioTopSection.introController.text.isNotEmpty) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return AnimatedDialog(
              title: StringManager.confirm.tr(),
              description: StringManager.willDeductCoins(roomCost , Methods.getLang()),
              conText: StringManager.confirm.tr(),
              cancelText: StringManager.cancel.tr(),
              isUpdateDialog: true,
              onTapCancel: () => Navigator.pop(context),
              onTap: () {
                Navigator.pop(context);
                if (userCoins >= roomCost) {
                  final parent =
                      context.findAncestorStateOfType<LiveStreamScreenState>();
                  parent?.disableBottomNav();
                  di<CreateRoomBloc>().add(
                    CreateAudioRoomEvent(
                      roomName: AudioTopSection.nameController.text,
                      roomCover: di<CreateRoomBloc>().state.image,
                      password: '',
                      roomIntero: AudioTopSection.introController.text,
                      roomType: "0",
                      type: "audio",
                    ),
                  );
                } else {
                  Methods.showToast(
                    context,
                    isError: true,
                    message: StringManager.goRecharge.tr(),
                  );
                  Navigator.pushNamed(context, Routes.coinsPage);
                }
              },
            );
          },
        );
      } else {
        Methods.showToast(
          context,
          message: StringManager.addRoomData.tr(),
          isError: true,
        );
      }
      return;
    }

    if (hasAudio) {
      final parent = context.findAncestorStateOfType<LiveStreamScreenState>();
      parent?.disableBottomNav();
      _handleRoomEntry(
        context,
        EnterRoomModel(
          ownerId: MyDataModel.getInstance().id,
          id: roomData.id,
          roomIntro: roomData.roomIntro,
          roomName: roomData.name,
          roomCover: roomData.cover,
          roomBackground: roomData.roomBackground,
          mode: roomData.mode.toString(),
          uuidOwnerRoom: MyDataModel.getInstance().uuid ?? "",
          giftPrice: roomData.giftPrice,
          ownerSpecialId: MyDataModel.getInstance().specialIdImage,
          ownerImageColor: MyDataModel.getInstance().imageColorEntity,
        ),
      );
    } else {
      if (di<CreateRoomBloc>().state.image != null &&
          AudioTopSection.nameController.text.isNotEmpty &&
          AudioTopSection.introController.text.isNotEmpty) {
        final parent = context.findAncestorStateOfType<LiveStreamScreenState>();
        parent?.disableBottomNav();
        di<CreateRoomBloc>().add(
          CreateAudioRoomEvent(
            roomName: AudioTopSection.nameController.text,
            roomCover: di<CreateRoomBloc>().state.image,
            password: '',
            roomIntero: AudioTopSection.introController.text,
            roomType: "0",
            type: "audio",
          ),
        );
      } else {
        Methods.showToast(
          context,
          message: StringManager.addRoomData.tr(),
          isError: true,
        );
      }
    }
  }

  void _handleRoomEntry(BuildContext context, EnterRoomModel data) {
    final parent = context.findAncestorStateOfType<LiveStreamScreenState>();
    parent?.enableBottomNav();
    if (MainController.streamType.value == 'single_live') {
      Navigator.pushReplacementNamed(
        context,
        Routes.singleVideoHomeScreen,
        arguments: RoomParameter(
          roomId: RoomData.instance.room.id.toString(),
          ownerId: MyDataModel.getInstance().id.toString(),
          myDataModel: MyDataModel.getInstance(),
          isLocked: false,
          isHost: true,
        ),
      );
    } else {
      Navigator.pop(context);
      Methods().enterRoom(
        context: context,
        isLive: false,
        roomData: RoomEntity(
          ownerId: MyDataModel.getInstance().id,
          id: data.id ?? 0,
          name: data.roomName ?? "",
          roomIntro: data.roomIntro ?? "",
          cover: data.roomCover ?? "",
          roomBackground: data.roomBackground ?? "",
          mode: data.mode.toString(),
          uuidOwnerRoom: MyDataModel.getInstance().uuid ?? "",
          giftPrice: data.giftPrice ?? "",
          ownerSpecialId: MyDataModel.getInstance().specialIdImage,
          ownerImageColor: MyDataModel.getInstance().imageColorEntity,
        ),
        isLocked: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UpdateRoomBloc, UpdateRoomStates>(
      bloc: di<UpdateRoomBloc>(),
      listenWhen: (previous, current) => goLive,
      listener: (context, state) {
        if (state.requestState.isLoaded) {
          goLive = false;
          RoomData.instance.room = EnterRoomModel(
            ownerId: MyDataModel.getInstance().id,
            roomIntro: state.data?.roomIntro ?? "",
            id: state.data?.id,
            roomName: state.data?.roomName ?? "",
            roomCover: state.data?.roomCover ?? "",
            roomBackground: state.data?.roomBackground ?? "",
            mode: state.data?.mode.toString() ?? '',
            uuidOwnerRoom: MyDataModel.getInstance().uuid ?? "",
            giftPrice: state.data?.giftPrice ?? "",
            ownerSpecialId: MyDataModel.getInstance().specialIdImage,
            ownerImageColor: MyDataModel.getInstance().imageColorEntity,
          );

          _handleRoomEntry(
            context,
            EnterRoomModel(
              ownerId: MyDataModel.getInstance().id,
              roomIntro: state.data?.roomIntro ?? "",
              id: state.data?.id,
              roomName: state.data?.roomName ?? "",
              roomCover: state.data?.roomCover ?? "",
              roomBackground: state.data?.roomBackground ?? "",
              mode: state.data?.mode.toString() ?? '',
              uuidOwnerRoom: MyDataModel.getInstance().uuid ?? "",
              giftPrice: state.data?.giftPrice ?? "",
              ownerSpecialId: MyDataModel.getInstance().specialIdImage,
              ownerImageColor: MyDataModel.getInstance().imageColorEntity,
            ),
          );
          di<CreateRoomBloc>().add(RemoveRoomImage());
        } else if (state.requestState.isError) {
          Methods.showToast(context, message: state.error, isError: true);
        }
      },
      child: BlocListener<CreateRoomBloc, CreateRoomStates>(
        bloc: di<CreateRoomBloc>(),
        listenWhen: (previous, current) => goLive,
        listener: (context, createState) {
          if (createState.reqState.isLoaded) {
            goLive = false;
            di<FetchMyRoomDataBloc>().add(const FetchMyRoomDataEvent());
            _handleRoomEntry(
              context,
              EnterRoomModel(
                ownerId: MyDataModel.getInstance().id,
                roomIntro: createState.createRoomData?.roomIntro ?? "",
                id: createState.createRoomData?.id,
                roomName: createState.createRoomData?.name,
                roomCover: MyDataModel.getInstance().profile?.image ?? "",
                roomBackground: createState.createRoomData?.background ?? "",
                mode: createState.createRoomData?.mode.toString() ?? '',
                uuidOwnerRoom: MyDataModel.getInstance().uuid ?? "",
                giftPrice: createState.createRoomData?.giftPrice ?? "",
                ownerSpecialId: MyDataModel.getInstance().specialIdImage,
                ownerImageColor: MyDataModel.getInstance().imageColorEntity,
              ),
            );
          } else if (createState.reqState.isLoading) {
            // Methods.showToast(context, isLoading: true);
          } else if (createState.reqState.isError) {
            final parent =
                context.findAncestorStateOfType<LiveStreamScreenState>();
            parent?.enableBottomNav();
            Methods.showToast(
              context,
              message: createState.createRoomMsg,
              isError: true,
            );
          }
        },
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BlocBuilder<CreateRoomBloc, CreateRoomStates>(
                  bloc: di<CreateRoomBloc>(),
                  builder: (context, createState) {
                    return BlocBuilder<UpdateRoomBloc, UpdateRoomStates>(
                      bloc: di<UpdateRoomBloc>(),
                      builder: (context, updateStatus) {
                        return MainButton(
                          title: widget.index == 0
                              ? StringManager.goLive.tr()
                              : widget.roomData.audio?.id != 0
                                  ? StringManager.enterRoom2.tr()
                                  : di<CreateRoomBloc>()
                                              .state
                                              .createPaidRoomEntity
                                              ?.isPaidRoom ??
                                          false
                                      ? StringManager.craeteRoomPaid(
                                          coins: di<CreateRoomBloc>()
                                              .state
                                              .createPaidRoomEntity!
                                              .paidRoomAmount)
                                      : StringManager.createRoom2.tr(),
                          titleSize: 14.sp,
                          isLoading: updateStatus.requestState.isLoading ||
                              createState.reqState.isLoading,
                          height: 45.h,
                          width: 250.w,
                          onTap: () {
                            if (di<CreateRoomBloc>()
                                        .state
                                        .createPaidRoomEntity
                                        ?.isPaidRoom ==
                                    true &&
                                (int.parse(di<CreateRoomBloc>()
                                            .state
                                            .createPaidRoomEntity
                                            ?.paidRoomAmount ??
                                        "0") >
                                    di<MyStoreBloc>().state.myStore?.coins) &&
                                widget.index == 1) {
                              Methods.showToast(
                                context,
                                isError: true,
                                message: StringManager.goRecharge.tr(),
                              );
                              Navigator.pushNamed(context, Routes.coinsPage);
                            } else {
                              _onGoLivePressed(
                                context,
                                hasLive: widget.roomData.live?.id != 0,
                                hasAudio: widget.roomData.audio?.id != 0,
                                liveRoom: widget.roomData.live!,
                                audioRoom: widget.roomData.audio!,
                              );
                            }
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
