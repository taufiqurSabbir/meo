import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/domain/entities/my_data_entity.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/manager/host_timer_manager/host_timer_bloc.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/live_room_header/live_num_of_visitors.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_states.dart';
import 'package:general/src/features/room_live/compnents/music/view/componantes/dialog_widget.dart';
import 'package:general/src/features/room_live/widgets/swip_animation_widget.dart';
import 'package:general/src/features/room_live/compnents/profile/live_profile_body.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/widgets/live_exit_dialog.dart';
import 'package:general/src/features/vip/vip.dart';

class LiveRoomHeader extends StatelessWidget {
  final EnterRoomModel room;
  final MyDataModel myDataModel;
  final String introRoom;
  final String roomName;
  final String roomImg;
  final String roomType;
  final String? specialIdImage;
  final ImageColorEntity? imageColorEntity;
  static bool isShareDialogOpen = false;

  const LiveRoomHeader({
    required this.roomName,
    required this.introRoom,
    required this.roomImg,
    required this.room,
    required this.myDataModel,
    super.key,
    required this.roomType,
    this.specialIdImage,
    this.imageColorEntity,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.paddingOnly(
        start: 8.0,
        end: 8.0,
        bottom: 8.0,
        top: ConstantsManager.isTempoApp ? 0 : 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: ScreenUtil().screenWidth,
            height: 50.h,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SwipeAnimated(
                  child: GestureDetector(
                    onTap: () {
                      if (HomePage.isConnectToInternet == true) {
                        showDialog(
                          context: navKey.currentState!.context,
                          builder: (context) => Dialog(
                            backgroundColor: Colors.transparent,
                            insetPadding: EdgeInsets.symmetric(
                              horizontal: ScreenUtil().screenHeight / 60,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                            child: FutureBuilder<Map<int, UserInRoomModel>>(
                              future: getUsersByIds([room.ownerId ?? 0]),
                              builder: (context, snapshot) {
                                return LiveProfileBody(
                                  userData: snapshot.data?[room.ownerId] ??
                                      const UserInRoomModel(),
                                  roomData: RoomData.instance.room,
                                  isMyProfile: room.ownerId ==
                                      MyDataModel.getInstance().id,
                                  userId: room.ownerId.toString(),
                                );
                              },
                            ),
                          ),
                        );
                      } else {
                        Methods.showToast(
                          context,
                          message: StringManager.pleaseCheckInternet.tr(),
                          isError: true,
                        );
                      }
                    },
                    child: OwnerOfRoom(
                      roomName: roomName,
                      roomData: room,
                      introRoom: introRoom,
                      roomImg: roomImg,
                      imageColorEntity: imageColorEntity,
                      specialIdImage: specialIdImage,
                    ),
                  ),
                ),
                const Spacer(),
                SwipeAnimated(
                  child: ValueListenableBuilder<Set<int>>(
                    valueListenable: MainController.usersInRoom,
                    builder: (context, users, _) {
                      return NumberOfSingleLiveVisitor(
                        ownerId: '${RoomData.instance.room.ownerId}',
                        vistors: users.toList(),
                        myDataModel: myDataModel,
                        roomData: RoomData.instance.room,
                      );
                    },
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    if (MainController.isHost) {
                      showDialog(
                        context: navKey.currentState!.context,
                        barrierDismissible: false,
                        builder: (context) => AnimatedDialog(
                          onTap: () async {
                            di<HomeBloc>().add(
                                const ChangeCurrentIndexEvent(currentIndex: 1));
                            Methods().exitFromRoom(
                              RoomData.instance.room.ownerId.toString(),
                              RoomData.instance.room.id ?? 0,
                              navKey.currentState!.context,
                              callback: () {
                                SuperBoomController.superBoomVideo.value = "";
                                ShowEntroWidget.showEntro.value = null;
                                Navigator.popUntil(
                                  navKey.currentState!.context,
                                  (route) =>
                                      route.settings.name == Routes.layout,
                                );
                              },
                            );
                          },
                          onTapCancel: () async {
                            Navigator.pop(context);
                          },
                          title: StringManager.leaveRoom.tr(),
                          description: StringManager.leaveRoomHint.tr(),
                        ),
                      );
                    } else {
                      showDialog(
                        context: context,
                        builder: (context) => Dialog(
                          backgroundColor: ColorManager.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          insetPadding:
                              const EdgeInsets.symmetric(horizontal: 30),
                          child: LiveExitDialog(
                            roomData: RoomData.instance.room,
                            myDataModel: MyDataModel.getInstance(),
                          ),
                        ),
                      );
                    }
                  },
                  child: Icon(
                    Icons.close,
                    size: 20.w,
                    color: ColorManager.white,
                  ),
                ),
              ],
            ),
          ),
          10.hBox,
          SwipeAnimated(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                RankWidget(roomEntity: room),
                if (MainController.isHost) ...[
                  5.wBox,
                  BlocBuilder<HostTimerBloc, HostTimerState>(
                    bloc: di<HostTimerBloc>(),
                    builder: (context, state) {
                      if (!state.isRunning) return const SizedBox();
                      return Container(
                        padding: context.paddingSymmetric(
                            vertical: 4.0, horizontal: 8.0),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: (0.25)),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          MainController().formatDuration(state.elapsedSeconds),
                          style: context.bodyMedium
                              .size(12)
                              .colorExt(ColorManager.whiteColor),
                        ),
                      );
                    },
                  ),
                ],
                const Spacer(),
                BlocBuilder<MusicSingleLiveBloc, MusicSingleLiveStates>(
                  bloc: di<MusicSingleLiveBloc>(),
                  buildWhen: (previous, current) {
                    return previous.nowPlaying != current.nowPlaying ||
                        previous.isPlayingSongFloatAnimation !=
                            current.isPlayingSongFloatAnimation;
                  },
                  builder: (context, state) {
                    return (state.isPlayingSongFloatAnimation == true)
                        ? GestureDetector(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (_) {
                                  return const Dialog(
                                    backgroundColor: ColorManager.transparent,
                                    insetPadding:
                                        EdgeInsets.symmetric(horizontal: 10),
                                    child: MusicDialog(),
                                  );
                                },
                              );
                            },
                            child: Container(
                              padding: context.paddingSymmetric(
                                  vertical: 4.0, horizontal: 8.0),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: (0.25)),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.music_note_outlined,
                                    color: Colors.white,
                                  ),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: 120.w,
                                      minWidth: 10.w,
                                    ),
                                    child: TextScroll(
                                      state.musicList[state.nowPlaying].name,
                                      velocity: const Velocity(
                                          pixelsPerSecond: Offset(50, 0)),
                                      pauseBetween:
                                          const Duration(milliseconds: 1000),
                                      style: context.bodyMedium
                                          .size(12)
                                          .colorExt(ColorManager.whiteColor)
                                          .w400,
                                      textDirection: TextDirection.ltr,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
