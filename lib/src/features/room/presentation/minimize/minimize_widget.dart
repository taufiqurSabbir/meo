import 'package:general/src/core/utils/pip_manager.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/core_managers.dart';
import 'package:draggable_float_widget/draggable_float_widget.dart';
import 'package:general/src/core/widgets/ripple_animation.dart';
import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';

class MinimizeWidget extends StatefulWidget {
  const MinimizeWidget({super.key});

  @override
  State<MinimizeWidget> createState() => _MinimizeWidgetState();
}

class _MinimizeWidgetState extends State<MinimizeWidget>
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
                Routes.roomScreen,
                arguments: RoomParameter(
                  myDataModel: MyDataModel.getInstance(),
                  isLocked: true,
                  isHost: MyDataModel.getInstance().id.toString() ==
                      RoomData.instance.room.ownerId.toString(),
                  roomId: RoomData.instance.room.id.toString(),
                  ownerId: RoomData.instance.room.ownerId.toString(),
                ),
              );
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                RippleAnimation(
                  borderRadius: 10,
                  color: ColorManager.primary,
                  repeat: true,
                  maxRadius: 40,
                  minRadius: 40,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: ColorManager.primary,
                        width: 4,
                      ),
                    ),
                    child: Stack(
                      alignment: AlignmentDirectional.bottomCenter,
                      children: [
                        ImageViewWidget(
                          height: 150.h,
                          width: 150.w,
                          url: RoomData.instance.room.roomCover ?? "",
                          radius: 8.r,
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(4, (index) {
                            final animation = Tween<double>(
                              begin: 0.4,
                              end: 1.0,
                            ).animate(
                              CurvedAnimation(
                                parent: animationControllers[index],
                                curve: Curves.easeInOut,
                              ),
                            );
                            return AnimatedBuilder(
                              animation: animation,
                              builder: (context, child) {
                                return Container(
                                  margin:
                                      context.paddingSymmetric(horizontal: 1.5),
                                  width: 2,
                                  height: 15 * animation.value,
                                  decoration: BoxDecoration(
                                    color: ColorManager.white,
                                    borderRadius: 5.radius,
                                  ),
                                );
                              },
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: -3.h,
                  end: -3.w,
                  child: GestureDetector(
                    onTap: () async {
                      if (HomePage.isConnectToInternet == true) {
                        ZegoLiveAudioRoomManagers().uninitPluginAndManagers();

                        ZegoUIKitPrebuiltLiveAudioRoomController()
                            .private
                            .uninitByPrebuilt();
                        ZegoUIKitPrebuiltLiveAudioRoomController()
                            .seat
                            .private
                            .uninitByPrebuilt();
                        ZegoUIKitPrebuiltLiveAudioRoomController()
                            .room
                            .private
                            .uninitByPrebuilt();
                        ZegoUIKitPrebuiltLiveAudioRoomController()
                            .user
                            .private
                            .uninitByPrebuilt();
                        ZegoUIKitPrebuiltLiveAudioRoomController()
                            .audioVideo
                            .private
                            .uninitByPrebuilt();
                        PiPManager.safelyDisposePiP();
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
                        size: 10.sp,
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
}
