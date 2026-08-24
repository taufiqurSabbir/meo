import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/room/presentation/component/buttons/emojie/emojie_widget.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/messages/view/input_board_button.dart';
import 'package:general/src/features/room_live/widgets/swip_animation_widget.dart';
import 'package:general/src/features/room_live/compnents/waiting_list/waiting_widget.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';
import 'package:general/src/features/room_live/view/video_live_widgets/guest_request.dart';
import 'package:zego_express_engine/zego_express_engine.dart';

class BottomBar extends StatefulWidget {
  final int userId;
  final String userName;
  final String userImage;
  final bool isHost;
  final String ownerId;
  final bool isVideo;
  final bool isMultiVideo;

  const BottomBar({
    super.key,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.isHost,
    required this.ownerId,
    required this.isVideo,
    required this.isMultiVideo,
  });

  @override
  State<BottomBar> createState() => BottomBarState();
}

class BottomBarState extends State<BottomBar> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.paddingOnly(bottom: 5),
      child: SizedBox(
        width: ScreenUtil().screenWidth,
        height: ScreenUtil().screenHeight * 0.06,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            5.wBox,
            const SwipeAnimated(
              child: ZegoLiveAudioRoomInRoomMessageInputBoardButton(),
            ),
            const Spacer(),
            if (widget.isHost) ...[
              _buildAudioToggle(),
              5.wBox,
              _buildMusicTool(context),
            ],
            5.wBox,
            _buildEmojiTool(context),
            SwipeAnimated(
              child: MainController.isHost
                  ? _buildRequest()
                  : ValueListenableBuilder(
                      valueListenable: MainController.invitedUsers,
                      builder: (context, value, child) {
                        if (value.contains(MyDataModel.getInstance().id)) {
                          return const SizedBox();
                        } else {
                          return _buildRequest();
                        }
                      },
                    ),
            ),
            5.wBox,
            SwipeAnimated(
              child: BasicToolButton(
                myDataModel: MyDataModel.getInstance(),
                roomId: RoomData.instance.room.id.toString(),
                ownerId: RoomData.instance.room.ownerId.toString(),
                isOnMic: true,
                roomData: RoomData.instance.room,
              ),
            ),
            5.wBox,
            GiftButton(
              users: ZegoUIKit().getAllUsers(),
              roomData: RoomData.instance.room,
              myDataModel: MyDataModel.getInstance(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequest() {
    return ValueListenableBuilder(
      valueListenable: MainController.waitingInvitationUsers,
      builder: (context, users, child) {
        return GestureDetector(
          onTap: () {
            if (MainController.isHost) {
              bottomDailog(
                context: context,
                widget: WaitingWidget(users: users),
              );
            } else {
              ZegoExpressEngine.instance.enableCamera(true);
              ZegoController().startPreview();
              bottomDailog(
                context: context,
                widget: const GuestRequest(
                  showButton: true,
                ),
              ).then((onValue) {
                ZegoController().stopPreview();
                ZegoExpressEngine.instance.enableCamera(false);
              });
            }
          },
          child: Stack(
            children: [
              _buildCircleAvatar(
                image: AssetsManager.request,
              ),
              if (MainController.isHost && users.isNotEmpty)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(3.5),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      users.length.toString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 6.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmojiTool(BuildContext context) {
    return SwipeAnimated(
      child: GestureDetector(
        onTap: () {
          bottomDailog(
            context: context,
            widget: EmojieWidget(
              userId: widget.userId.toString(),
              roomId: RoomData.instance.room.ownerId.toString(),
            ),
          );
        },
        child: Container(
          padding: context.paddingAll(5),
          child: Container(
            padding: context.paddingAll(9),
            decoration: BoxDecoration(
              color: ColorManager.white.withValues(alpha: 0.1),
              borderRadius: 30.radius,
            ),
            child: Icon(
              Icons.emoji_emotions,
              size: 20.sp,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMusicTool(BuildContext context) {
    return SwipeAnimated(
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(context, Routes.musicSingleLivePage);
        },
        child: Container(
          padding: context.paddingAll(5),
          decoration: BoxDecoration(
            color: ColorManager.white.withValues(alpha: 0.1),
            borderRadius: 30.radius,
          ),
          child: Image.asset(
            AssetsManager.musicIcon,
            width: 25.w,
            height: 25.h,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildAudioToggle() {
    return SwipeAnimated(
      child: ValueListenableBuilder<Set<int>>(
        valueListenable: MainController.mutedAudioUsers,
        builder: (context, users, child) {
          bool isMuted = users.contains(widget.userId);
          return GestureDetector(
            onTap: () async {
              MainController().toggleMic(widget.userId);
            },
            child: _buildCircleAvatar(
              icon: isMuted ? Icons.mic_off : Icons.mic,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCircleAvatar({IconData? icon, String? image, double? size}) {
    return CircleAvatar(
      radius: 17.r,
      backgroundColor: Colors.white.withOpacity(.2),
      child: icon != null
          ? Icon(
              icon,
              color: Colors.white,
              size: size ?? 23.sp,
            )
          : Image.asset(
              image!,
              width: (image == AssetsManager.videoOff ||
                      image == AssetsManager.videoOn)
                  ? size ?? 20.w
                  : size ?? 39.w,
              height: (image == AssetsManager.videoOff ||
                      image == AssetsManager.videoOn)
                  ? size ?? 20.h
                  : size ?? 39.h,
              color: Colors.white,
            ),
    );
  }
}
