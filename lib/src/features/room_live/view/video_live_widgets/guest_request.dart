import 'package:general/src/core/index.dart';
import 'package:general/src/features/room_live/compnents/beauty_effects/zego_beauty_effect_sheet.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';

class GuestRequest extends StatelessWidget {
  final bool showButton;
  const GuestRequest({super.key, required this.showButton});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.6,
      width: MediaQuery.sizeOf(context).width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: 15.radiusCircular,
          topRight: 15.radiusCircular,
        ),
        color: Colors.black,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 20.w,
          vertical: 20.h,
        ),
        child: Column(
          children: [
            Container(
              width: MediaQuery.sizeOf(context).width,
              height: 300.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15.r),
              ),
              child: _buildVideoOrPlaceholder(MyDataModel.getInstance().id),
            ),
            20.hBox,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAudioToggle(),
                _buildToggleCamera(),
                if (ConstantsManager.hasFilter) _buildFilters(context),
              ],
            ),
            if (showButton) 20.hBox,
            if (showButton)
              MainButton(
                title: "Request",
                height: 50.h,
                titleSize: 16.sp,
                onTap: () {
                  if (MainController.waitingInvitationUsers.value
                      .contains(MyDataModel.getInstance().id)) {
                    Methods.showToast(
                      context,
                      isError: true,
                      message: StringManager.youAlreadySentRequest.tr(),
                    );
                  } else {
                    MainController().sendRTM(map: {
                      'action': 'ask_invitation_from_host',
                      'userId': MyDataModel.getInstance().id,
                      'name': MyDataModel.getInstance().name,
                      'image': MyDataModel.getInstance().profile?.image ?? ""
                    });
                    MainController.waitingInvitationUsers.value
                        .add(MyDataModel.getInstance().id ?? 0);
                    MainController.waitingInvitationUsers.notifyListeners();
                    Methods.showToast(
                      context,
                      message: StringManager.requestSent.tr(),
                    );
                    Navigator.pop(context);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showBeautyEffectSheet(context);
      },
      child: _buildActionButton(
        context: context,
        text: StringManager.beauty.tr(),
        icon: Icons.face_retouching_natural,
      ),
    );
  }

  Widget _buildToggleCamera() {
    return ValueListenableBuilder<Set<int>>(
      valueListenable: MainController.mutedVideoUsers,
      builder: (context, users, _) {
        bool isMuted = users.contains(MyDataModel.getInstance().id);
        return GestureDetector(
          onTap: () {
            MainController().toggleCamera(MyDataModel.getInstance().id ?? 0);
          },
          child: _buildActionButton(
            context: context,
            text: StringManager.camera.tr(),
            image: isMuted ? AssetsManager.videoOff : AssetsManager.videoOn,
          ),
        );
      },
    );
  }

  Widget _buildAudioToggle() {
    return ValueListenableBuilder<Set<int>>(
      valueListenable: MainController.mutedAudioUsers,
      builder: (context, users, child) {
        bool isMuted = users.contains(MyDataModel.getInstance().id);
        return GestureDetector(
          onTap: () async {
            MainController().toggleMic(MyDataModel.getInstance().id ?? 0);
          },
          child: _buildActionButton(
            context: context,
            text: isMuted ? StringManager.unMute.tr() : StringManager.mute.tr(),
            icon: isMuted ? Icons.mic_off : Icons.mic,
          ),
        );
      },
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String text,
    IconData? icon,
    String? image,
    double? size,
  }) {
    return Column(
      children: [
        CircleAvatar(
          radius: 19.r,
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
        ),
        SizedBox(height: 4.h),
        TextWidget(
          text,
          style: context.bodyMedium.colorExt(ColorManager.whiteColor),
        ),
      ],
    );
  }

  Widget _buildVideoOrPlaceholder(dynamic userId) {
    return _buildZegoVideoView(userId);
    // if (MainController.type == "agora") {
    //   return _buildAgoraVideoView(userId);
    // } else {
    //   return _buildZegoVideoView(userId);
    // }
  }

  // Widget _buildAgoraVideoView(dynamic userId) {
  //   return ValueListenableBuilder(
  //     valueListenable: MainController.mutedVideoUsers,
  //     builder: (context, users, _) {
  //       final bool isMuted = users.contains(userId);
  //       if (isMuted) {
  //         return _buildMutedUserView(context);
  //       }
  //       return ClipRRect(
  //         borderRadius: BorderRadius.circular(15.r),
  //         child: AgoraVideoView(
  //           controller: VideoViewController(
  //             rtcEngine: AgoraVideoController.engine,
  //             canvas: const VideoCanvas(
  //               uid: 0,
  //             ),
  //             useAndroidSurfaceView: true,
  //             useFlutterTexture: true,
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  Widget _buildZegoVideoView(dynamic userId) {
    // Check if user is on seat and has camera on
    return ValueListenableBuilder(
      valueListenable: MainController.mutedVideoUsers,
      builder: (context, users, _) {
        final bool isMuted = users.contains(userId);

        if (isMuted) {
          return _buildMutedUserView(context);
        }

        // User has camera on, show video
        return ClipRRect(
          borderRadius: BorderRadius.circular(15.r),
          child: ValueListenableBuilder<Widget>(
            valueListenable: ZegoController.localView,
            builder: (context, value, child) {
              if (value == Container()) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              } else {
                return value;
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildMutedUserView(BuildContext context) {
    return Container(
      width: 140.h,
      height: 180.w,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.5),
        border: Border.all(color: Colors.white, width: .5),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ImageViewWidget(
            url: MyDataModel.getInstance().profile?.image ?? "",
            radius: 25,
            width: 50.w,
            height: 50.h,
          ),
          TextWidget(
            MyDataModel.getInstance().name ?? '',
            style: context.bodyMedium.colorExt(ColorManager.whiteColor),
          ),
        ],
      ),
    );
  }
}
