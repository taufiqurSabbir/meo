import 'package:flutter/cupertino.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';
import 'package:draggable_float_widget/draggable_float_widget.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';

class MinimizeLiveWidget extends StatefulWidget {
  const MinimizeLiveWidget({super.key});

  @override
  State<MinimizeLiveWidget> createState() => _MinimizeLiveWidgetState();
}

class _MinimizeLiveWidgetState extends State<MinimizeLiveWidget>
    with TickerProviderStateMixin {
  List<AnimationController> animationControllers = [];

  @override
  void initState() {
    super.initState();
    for (int index = 0; index < 4; index++) {
      final controller = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 400 + (index * 100)),
      )..repeat(reverse: true);

      animationControllers.add(controller);
    }
  }

  @override
  void dispose() {
    for (final controller in animationControllers) {
      controller.dispose();
    }
    animationControllers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: LayoutPage.isKeepInRoom,
      builder: (BuildContext context, bool value, Widget? child) {
        if (value) {
          return DraggableFloatWidget(
            width: 130.w,
            height: 150.h,
            key: const ValueKey("minimize_widget"),
            config: const DraggableFloatWidgetBaseConfig(
              initPositionYInTop: false,
              initPositionYMarginBorder: 200,
              borderTopContainTopBar: true,
              borderBottom: 30,
            ),
            onTap: () {
              Navigator.pushNamed(
                navKey.currentState!.context,
                Routes.singleVideoHomeScreen,
                arguments: RoomParameter(
                  myDataModel: MyDataModel.getInstance(),
                  isLocked: true,
                  isHost: MyDataModel.getInstance().id.toString() ==
                      RoomData.instance.room.ownerId.toString(),
                  roomId: RoomData.instance.room.id.toString(),
                  ownerId: RoomData.instance.room.ownerId.toString(),
                ),
              );
              LayoutPage.isKeepInRoom.value = false;
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: MainController.isFrontCamera,
                  builder: (context, isFrontCamera, child) {
                    return ValueListenableBuilder<Set<int>>(
                      valueListenable: MainController.mutedVideoUsers,
                      builder: (context, users, child) {
                        return users.contains(RoomData.instance.room.ownerId)
                            ? buildMutedView()
                            : ValueListenableBuilder<List<Map<int, Widget>>>(
                                valueListenable: ZegoController.remoteViews,
                                builder: (context, remoteViews, child) {
                                  final userId = RoomData.instance.room.ownerId;
                                  final userView = remoteViews
                                      .firstWhere(
                                          (map) => map.containsKey(userId),
                                          orElse: () => {})
                                      .values
                                      .firstOrNull;

                                  if (userView == null) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  } else {
                                    return userView;
                                  }
                                },
                              );
                      },
                    );
                  },
                ),
                PositionedDirectional(
                  top: -3.h,
                  end: -3.w,
                  child: GestureDetector(
                    onTap: () async {
                      if (HomePage.isConnectToInternet == true) {
                        Methods().exitFromRoom(
                          RoomData.instance.room.ownerId.toString(),
                          RoomData.instance.room.id!,
                          navKey.currentState!.context,
                        );
                      } else {
                        showDialog(
                          context: context,
                          builder: (_) => AnimatedDialog(
                            title: StringManager.noConnection.tr(),
                            description: StringManager.internetConnection.tr(),
                            needPopScope: false,
                            isHideConfirm: true,
                            cancelText: StringManager.cancel.tr(),
                            isUpdateDialog: true,
                            onTapCancel: () async {
                              Navigator.pop(context);
                            },
                          ),
                        );
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: ColorManager.black..withValues(alpha: (0.5)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: context.paddingAll(5),
                      child: Icon(
                        CupertinoIcons.clear,
                        color: Colors.white,
                        size: 13.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        } else {
          return const SizedBox();
        }
      },
    );
  }

  Widget buildMutedView() {
    return Container(
      width: 130.w,
      height: 150.h,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          ValueListenableBuilder(
            valueListenable: MainController.mutedAudioUsers,
            builder: (context, value, child) {
              return value.contains(
                      int.parse(RoomData.instance.room.ownerId.toString()))
                  ? const SizedBox()
                  : ShowSVGA(
                      svgaAssetPath: AssetsManager.soundWaves,
                      width: 50,
                      height: 50,
                    );
            },
          ),
          ImageViewWidget(
            url: RoomData.instance.room.ownerImage ?? '',
            boxFit: BoxFit.cover,
            width: 50,
            height: 50,
            radius: 60,
          ),
        ],
      ),
    );
  }
}
