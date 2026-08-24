// Dart imports:
import 'dart:math';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';

// Project imports:
import 'package:general/zego/zego_uikit/src/components/audio_video/avatar/ripple_avatar.dart';
import 'package:general/zego/zego_uikit/src/services/internal/internal.dart';

class ZegoAvatar extends StatelessWidget {
  final Size avatarSize;
  final ZegoUIKitUser? user;
  final bool showAvatar;
  final bool showSoundLevel;
  final Size? soundLevelSize;
  final Color? soundLevelColor;
  final ZegoAvatarBuilder? avatarBuilder;

  final String? mixerStreamID;

  const ZegoAvatar({
    super.key,
    required this.avatarSize,
    this.user,
    this.showAvatar = true,
    this.showSoundLevel = false,
    this.soundLevelSize,
    this.soundLevelColor,
    this.avatarBuilder,
    this.mixerStreamID,
  });

  @override
  Widget build(BuildContext context) {
    if (!showAvatar || user == null) {
      return Container(color: ColorManager.transparent);
    }
    final centralAvatar = SizedBox(
      width: RoomData.instance.kLayoutMode == LayoutMode.seats8
          ? avatarSize.width - 10.zR
          : avatarSize.width,
      height: RoomData.instance.kLayoutMode == LayoutMode.seats8
          ? avatarSize.width - 10.zR
          : avatarSize.width,
      child: avatarBuilderWithURL(context, avatarSize, user, {}),
    );
    return Center(
      child: RoomData.instance.kLayoutMode == LayoutMode.seats8
          ? Stack(
              children: [
                SizedBox.fromSize(
                  size: showSoundLevel ? soundLevelSize : avatarSize,
                  child: showSoundLevel
                      ? ZegoRippleAvatar(
                          user: user,
                          color: soundLevelColor ?? const Color(0xff6a6b6f),
                          minRadius: min(avatarSize.width - 20.zR,
                                  avatarSize.height - 20.zR) /
                              2,
                          radiusIncrement: 0.06,
                          mixerStreamID: mixerStreamID,
                          child: centralAvatar,
                        )
                      : centralAvatar,
                ),
                if (user?.inRoomAttributes.value['f2'] != '' &&
                    user?.inRoomAttributes.value['f2'] != null)
                  Positioned(
                    top: 0.h,
                    left: -5.w,
                    right: -5.w,
                    bottom: 0.h,
                    child:
                        user?.inRoomAttributes.value['f2']!.contains('png') ==
                                true
                            ? ImageViewWidget(
                                url: user?.inRoomAttributes.value['f2'] ?? "",
                                isFromRoom: true,
                                height: 90.h,
                                radius: 50,
                              )
                            : CacheSvgaWidget(
                                url: user?.inRoomAttributes.value['f2'] ?? "",
                                height: 90.h,
                              ),
                  ),
                ValueListenableBuilder<bool>(
                  valueListenable:
                      ZegoUIKit().getMicrophoneStateNotifier(user!.id),
                  builder: (context, isMicrophoneEnabled, _) {
                    return isMicrophoneEnabled
                        ? const SizedBox()
                        : Positioned(
                            bottom: 30.zR,
                            right: 0,
                            child: Container(
                              width: 15.w,
                              height: 15.h,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Image.asset(
                                AssetsManager.muteUser,
                                color: Colors.red,
                                scale: 7,
                              ),
                            ),
                          );
                  },
                ),
              ],
            )
          : SizedBox.fromSize(
              size: showSoundLevel ? soundLevelSize : avatarSize,
              child: showSoundLevel
                  ? ZegoRippleAvatar(
                      user: user,
                      color: soundLevelColor ?? const Color(0xff6a6b6f),
                      minRadius: min(avatarSize.width, avatarSize.height) / 2,
                      radiusIncrement: 0.06,
                      mixerStreamID: mixerStreamID,
                      child: centralAvatar,
                    )
                  : centralAvatar,
            ),
    );
  }

  Widget avatarBuilderWithURL(
    BuildContext context,
    Size size,
    ZegoUIKitUser? user,
    Map<String, dynamic> extraInfo,
  ) {
    return ValueListenableBuilder(
      valueListenable: ZegoUIKitUserPropertiesNotifier(
        user ?? ZegoUIKitUser.empty(),
      ),
      builder: (context, _, __) {
        final avatarURL = user?.inRoomAttributes.value.avatarURL ?? '';
        return avatarBuilder?.call(
              context,
              size,
              user,
              extraInfo,
            ) ??
            (avatarURL.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: avatarURL,
                    imageBuilder: (context, imageProvider) => Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: imageProvider,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    progressIndicatorBuilder:
                        (context, url, downloadProgress) =>
                            CircularProgressIndicator(
                      value: downloadProgress.progress,
                    ),
                    errorWidget: (context, url, error) {
                      ZegoLoggerService.logError(
                        '$user avatar url($url) error:$error',
                        tag: 'uikit-component',
                        subTag: 'avatar',
                      );
                      return circleName(context, avatarSize, user);
                    },
                  )
                : circleName(context, avatarSize, user));
      },
    );
  }

  Widget circleName(BuildContext context, Size size, ZegoUIKitUser? user) {
    final userName = user?.name ?? '';
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xffDBDDE3),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          userName.isNotEmpty ? userName.characters.first : '',
          style: TextStyle(
            fontSize: showSoundLevel ? size.width / 4 : size.width / 5 * 4,
            color: const Color(0xff222222),
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }
}
