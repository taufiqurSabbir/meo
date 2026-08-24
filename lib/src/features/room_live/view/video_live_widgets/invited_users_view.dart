import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';
import 'package:general/src/features/room_live/view/video_live_widgets/guest_request.dart';
import '../../../../../../reels_viewer/reels_viewer.dart';

class InvitedUsersView extends StatefulWidget {
  const InvitedUsersView({super.key});

  @override
  State<InvitedUsersView> createState() => _InvitedUsersViewState();
}

class _InvitedUsersViewState extends State<InvitedUsersView> {
  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return ValueListenableBuilder<List<int>>(
      valueListenable: MainController.invitedUsers,
      builder: (context, users, _) {
        // Render a vertical column aligned to the screen side depending on locale
        return Align(
          alignment: isRtl ? Alignment.centerLeft : Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.only(
              left: 12.w,
              right: 12.w,
              bottom: 150.h,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    isRtl ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                children: users.map<Widget>((userId) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: SizedBox(
                      width: 110.w,
                      height: 120.h,
                      child: _buildUserCard(userId),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUserCard(dynamic userId) {
    return GestureDetector(
      onTap: () {
        if (_guestControls(userId)) {
          bottomDailog(
            context: context,
            widget: const GuestRequest(
              showButton: false,
            ),
          );
        }
      },
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _buildVideoOrPlaceholder(userId),
            if (_guestControls(userId) || _hostControls(userId))
              Padding(
                padding: const EdgeInsets.all(3),
                child: _buildCloseButton(userId),
              ),
            _diamondsWidget(userId),
          ],
        ),
      ),
    );
  }

  Widget _diamondsWidget(dynamic userId) {
    return Positioned(
      top: 5,
      left: 5,
      child: ValueListenableBuilder<Map<int, int>>(
        valueListenable: MainController.invitedUsersGiftPrices,
        builder: (context, value, child) {
          return Container(
            padding: context.paddingSymmetric(vertical: 2.0, horizontal: 4.0),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: (0.25)),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  AssetsManager.diamondsIcon,
                  scale: 5,
                ),
                3.wBox,
                Text(
                  value[int.parse(userId.toString())] == null
                      ? "0"
                      : value[int.parse(userId.toString())].toString(),
                  style:
                      context.bodyMedium.size(10).colorExt(ColorManager.white),
                ),
              ],
            ),
          );
        },
      ),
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
  //         return _buildMutedUserView(userId);
  //       }

  //       final isLocalUser = userId == MyDataModel.getInstance().id;
  //       return ClipRRect(
  //         borderRadius: BorderRadius.circular(10.r),
  //         child: AgoraVideoView(
  //           controller: isLocalUser
  //               ? VideoViewController(
  //                   rtcEngine: AgoraVideoController.engine,
  //                   canvas: const VideoCanvas(
  //                     uid: 0,
  //                   ),
  //                   useAndroidSurfaceView: true,
  //                   useFlutterTexture: true,
  //                 )
  //               : VideoViewController.remote(
  //                   rtcEngine: AgoraVideoController.engine,
  //                   canvas: VideoCanvas(
  //                     uid: userId,
  //                     mirrorMode: VideoMirrorModeType.videoMirrorModeEnabled,
  //                   ),
  //                   connection: RtcConnection(
  //                     channelId: RoomData.instance.room.id.toString(),
  //                   ),
  //                   useAndroidSurfaceView: true,
  //                   useFlutterTexture: true,
  //                 ),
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
        final isLocalUser =
            userId.toString() == MyDataModel.getInstance().id.toString();

        if (isMuted) {
          return _buildMutedUserView(userId);
        }

        // User has camera on, show video
        return ClipRRect(
          key: RoomScreenState.seatAvatarKeys[userId.toString()],
          borderRadius: BorderRadius.circular(10.r),
          child: isLocalUser
              ? ValueListenableBuilder<Widget>(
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
                )
              : ValueListenableBuilder(
                  valueListenable: ZegoController.remoteViews,
                  builder: (context, remoteViews, _) {
                    final userView = remoteViews.firstWhere(
                      (view) => view.containsKey(userId),
                      orElse: () => <int, Widget>{},
                    );

                    if (userView.isEmpty) {
                      return _buildMutedUserView(userId);
                    }

                    return userView[userId] ?? _buildMutedUserView(userId);
                  },
                ),
        );
      },
    );
  }

  Widget _buildMutedUserView(dynamic userId) {
    return FutureBuilder<Map<int, UserInRoomModel>>(
      future: getUsersByIds([userId]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            userId == 0) {
          return const CircularProgressIndicator();
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading user data'));
        }
        if (!snapshot.hasData) return const SizedBox();
        final user = snapshot.data?[userId] ?? const UserInRoomModel();
        return Container(
          width: 140.h,
          height: 180.w,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: (0.25)),
            border: Border.all(color: Colors.white, width: .5),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildUserAvatarWithEmoji(user),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 100.w,
                  minWidth: 10.w,
                ),
                child: TextScroll(
                  user.name ?? '',
                  velocity: const Velocity(pixelsPerSecond: Offset(50, 0)),
                  pauseBetween: const Duration(milliseconds: 1000),
                  style: context.bodyMedium
                      .size(12)
                      .colorExt(ColorManager.whiteColor)
                      .w400,
                  textDirection: TextDirection.ltr,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUserAvatarWithEmoji(UserInRoomModel user) {
    return Stack(
      alignment: Alignment.center,
      children: [
        ValueListenableBuilder(
          valueListenable: MainController.mutedAudioUsers,
          builder: (context, value, child) {
            return value.contains(int.parse(user.id.toString()))
                ? const SizedBox()
                : ShowSVGA(
                    svgaAssetPath: AssetsManager.soundWaves,
                    width: 70,
                    height: 70,
                  );
          },
        ),
        ImageViewWidget(
          key: RoomScreenState.seatAvatarKeys[user.id.toString()],
          url: user.image ?? "",
          radius: 25,
          width: 50.w,
          height: 50.h,
        ),
      ],
    );
  }

  bool _guestControls(dynamic userId) {
    final myId = MyDataModel.getInstance().id;
    return userId == myId;
  }

  bool _hostControls(dynamic userId) {
    final ownerId = RoomData.instance.room.ownerId;
    final myId = MyDataModel.getInstance().id;
    return myId == ownerId;
  }

  Widget _buildCloseButton(dynamic userId) {
    return Align(
      alignment: AlignmentDirectional.topEnd,
      child: GestureDetector(
        onTap: () {
          if (userId == MyDataModel.getInstance().id) {
            // if (MainController.type == "agora") {
            //   AgoraVideoController().endLive(userId);
            // } else {
            //   ZegoController().takeOffSeat(userId);
            // }
            ZegoController().takeOffSeat(userId);
          }
          MainController().sendRTM(
            map: {
              'action': 'close_invitation',
              'userId': userId,
            },
          );
          GiftUser.userOnMicsForGifts
              .removeWhere((key, value) => value.id == userId.toString());

          MainController.invitedUsers.value.remove(userId);
          MainController.invitedUsers.notifyListeners();
          ZegoController().setVideoConfig();
        },
        child: const Icon(Icons.close, color: Colors.white),
      ),
    );
  }
}
