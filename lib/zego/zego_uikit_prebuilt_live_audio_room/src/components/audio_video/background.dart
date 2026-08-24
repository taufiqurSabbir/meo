// Dart imports:

import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room/presentation/component/pk/pk_functions.dart';
import 'package:general/src/features/room/presentation/room_controller.dart';

// Package imports:
import 'package:general/zego/zego_uikit/zego_uikit.dart';

// Project imports:
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/audio_video/audio_room_layout.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/audio_video/defines.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/defines.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/config.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/seat/seat_manager.dart';

/// @nodoc
class ZegoLiveAudioRoomSeatBackground extends StatefulWidget {
  final Size size;
  final ZegoUIKitUser? user;
  final Map<String, dynamic> extraInfo;

  final ZegoLiveAudioRoomSeatManager seatManager;
  final ZegoUIKitPrebuiltLiveAudioRoomConfig config;

  const ZegoLiveAudioRoomSeatBackground({
    super.key,
    this.user,
    this.extraInfo = const {},
    required this.size,
    required this.seatManager,
    required this.config,
  });

  @override
  State<ZegoLiveAudioRoomSeatBackground> createState() =>
      _ZegoSeatForegroundState();
}

/// @nodoc
class _ZegoSeatForegroundState extends State<ZegoLiveAudioRoomSeatBackground> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.config.seat.backgroundBuilder?.call(
              context,
              widget.size,
              ZegoUIKit().getUser(widget.user?.id ?? ''),
              widget.extraInfo,
            ) ??
            Container(color: ColorManager.transparent),
        ...null == widget.user
            ? [
                emptySeat(),
              ]
            : [],
      ],
    );
  }

  Widget emptySeat() {
    return ValueListenableBuilder<bool>(
      valueListenable: PkController.showPK,
      builder: (context, isShowPK, _) {
        return Positioned(
          top: avatarPosTop,
          left: RoomData.instance.kLayoutMode == LayoutMode.seats8
              ? getAvatarPos()
              : avatarPosLeft,
          child: Container(
            width: RoomData.instance.kLayoutMode == LayoutMode.seats8
                ? 80.zR
                : seatIconWidth,
            height: RoomData.instance.kLayoutMode == LayoutMode.seats8
                ? 80.zR
                : seatIconWidth,
            padding: EdgeInsets.only(bottom: 3.h),
            decoration:
                (RoomData.instance.kLayoutMode != LayoutMode.cinemaMode) &&
                        !isShowPK
                    ? BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.white.withOpacity(0.0),
                            Colors.white.withOpacity(0.5),
                          ],
                          center: Alignment.center,
                          radius: 0.95,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10,
                          ),
                        ],
                      )
                    : null,
            child: ValueListenableBuilder<Set<int>>(
              valueListenable: RoomData.instance.unavailableSeats,
              builder: (context, lockedSeats, _) {
                final userSeatIndex = int.tryParse(
                      widget.extraInfo[layoutGridItemIndexKey].toString(),
                    ) ??
                    -1;

                if (lockedSeats.contains(userSeatIndex)) {
                  return Center(
                    child: Image.asset(
                      AssetsManager.lockSeat,
                      scale: 15,
                    ),
                  );
                } else if (isShowPK) {
                  if (PkController.teamRed
                      .contains(widget.extraInfo['index'])) {
                    return Image.asset(AssetsManager.team1);
                  } else if (PkController.teamBlue
                      .contains(widget.extraInfo['index'])) {
                    return Image.asset(AssetsManager.team2);
                  }
                }

                return getSeatImage(userSeatIndex);
              },
            ),
          ),
        );
      },
    );
  }

  double getAvatarPos() {
    if (widget.extraInfo['index'] == 0) {
      return 40.zR;
    } else if (widget.extraInfo['index'] == 1) {
      return 15.zR;
    } else if (widget.extraInfo['index'] == 2) {
      return 40.zR;
    } else if (widget.extraInfo['index'] == 3) {
      return 15.zR;
    } else if (widget.extraInfo['index'] == 4) {
      return 45.zR;
    } else if (widget.extraInfo['index'] == 5) {
      return 30.zR;
    } else if (widget.extraInfo['index'] == 6) {
      return 50.zR;
    } else if (widget.extraInfo['index'] == 7) {
      return 35.zR;
    } else {
      return 0.zR;
    }
  }

  Widget getSeatImage(int index) {
    if (PkController.showPK.value) {
      if (index == 0) {
        return (widget.config.seat.openIcon ??
            ZegoLiveAudioRoomImage.asset(
              ZegoLiveAudioRoomIconUrls.seatEmpty,
            ));
      } else {
        return Container();
      }
    } else {
      return (widget.config.seat.openIcon ??
          ZegoLiveAudioRoomImage.asset(
            ZegoLiveAudioRoomIconUrls.seatEmpty,
          ));
    }
  }
  }