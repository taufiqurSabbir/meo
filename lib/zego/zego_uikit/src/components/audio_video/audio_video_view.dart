// Dart imports:
import 'dart:core';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/charisma/bloc/charisma_bloc.dart';
import 'package:general/src/features/room/room.dart';

/// display user audio and video information,
/// and z order of widget(from bottom to top) is:
/// 1. background view
/// 2. video view
/// 3. foreground view
class ZegoAudioVideoView extends StatefulWidget {
  const ZegoAudioVideoView({
    super.key,
    required this.user,
    this.backgroundBuilder,
    this.foregroundBuilder,
    this.borderRadius,
    this.borderColor,
    this.extraInfo,
    this.avatarConfig,
  });

  final ZegoUIKitUser? user;

  /// foreground builder, you can display something you want on top of the view,
  /// foreground will always show
  final ZegoAudioVideoViewForegroundBuilder? foregroundBuilder;

  /// background builder, you can display something when user close camera
  final ZegoAudioVideoViewBackgroundBuilder? backgroundBuilder;

  final double? borderRadius;
  final Color? borderColor;
  final Map<String, dynamic>? extraInfo;

  final ZegoAvatarConfig? avatarConfig;

  @override
  State<ZegoAudioVideoView> createState() => _ZegoAudioVideoViewState();
}

class _ZegoAudioVideoViewState extends State<ZegoAudioVideoView> {
  @override
  Widget build(BuildContext context) {
    return circleBorder(
      child: Stack(
        children: [
          background(),
          // videoView(),
          foreground(),
        ],
      ),
    );
  }

  Widget videoView() {
    if (widget.user == null) {
      return Container(color: ColorManager.transparent);
    }

    return StreamBuilder<List<ZegoUIKitUser>>(
      stream: ZegoUIKit().getUserListStream(),
      builder: (context, snapshot) {
        return ZegoUIKit().getUser('${widget.user?.id}').isEmpty()
            ? Container()
            : ValueListenableBuilder<bool>(
                valueListenable:
                    ZegoUIKit().getCameraStateNotifier('${widget.user?.id}'),
                builder: (context, isCameraOn, _) {
                  if (!isCameraOn) {
                    ZegoLoggerService.logInfo(
                      '${widget.user?.id}\'s camera is not open',
                      tag: 'uikit-component',
                      subTag: 'audio video view',
                    );

                    /// hide video view when use close camera
                    return Container(color: ColorManager.transparent);
                  }

                  return SizedBox.expand(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return ValueListenableBuilder<Widget?>(
                          valueListenable: ZegoUIKit()
                              .getAudioVideoViewNotifier('${widget.user?.id}'),
                          builder: (context, userView, _) {
                            if (userView == null) {
                              ZegoLoggerService.logError(
                                '${widget.user?.id}\'s view is null',
                                tag: 'uikit-component',
                                subTag: 'audio video view',
                              );

                              /// hide video view when use not found
                              return Container(color: ColorManager.transparent);
                            }

                            ZegoLoggerService.logInfo(
                              'render ${widget.user?.id}\'s view',
                              tag: 'uikit-component',
                              subTag: 'audio video view',
                            );

                            return userView;
                          },
                        );
                      },
                    ),
                  );
                },
              );
      },
    );
  }

  Widget background() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            ValueListenableBuilder(
              valueListenable: ZegoUIKitUserPropertiesNotifier(
                widget.user ?? ZegoUIKitUser.empty(),
              ),
              builder: (context, _, __) {
                return widget.backgroundBuilder?.call(
                      context,
                      Size(constraints.maxWidth, constraints.maxHeight),
                      widget.user,
                      widget.extraInfo ?? {},
                    ) ??
                    Container(color: ColorManager.transparent);
              },
            ),
            avatar(constraints.maxWidth, constraints.maxHeight),
          ],
        );
      },
    );
  }

  Widget foreground() {
    if (widget.foregroundBuilder != null) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return Stack(children: [
            ValueListenableBuilder(
              valueListenable: ZegoUIKitUserPropertiesNotifier(
                widget.user ?? ZegoUIKitUser.empty(),
              ),
              builder: (context, _, __) {
                return widget.foregroundBuilder!.call(
                  context,
                  Size(constraints.maxWidth, constraints.maxHeight),
                  widget.user,
                  widget.extraInfo ?? {},
                );
              },
            ),
          ]);
        },
      );
    }

    return Container(color: ColorManager.transparent);
  }

  Widget circleBorder({required Widget child}) {
    if (widget.borderRadius == null) {
      return child;
    }

    final decoration = BoxDecoration(
      border: Border.all(
          color: widget.borderColor ?? const Color(0xffA4A4A4), width: 1),
      borderRadius: BorderRadius.all(Radius.circular(widget.borderRadius!)),
    );

    return Container(
      decoration: decoration,
      child: PhysicalModel(
        color: widget.borderColor ?? const Color(0xffA4A4A4),
        borderRadius: BorderRadius.all(Radius.circular(widget.borderRadius!)),
        clipBehavior: Clip.antiAlias,
        elevation: 6.0,
        shadowColor: (widget.borderColor ?? const Color(0xffA4A4A4))
            .withValues(alpha: (0.3)),
        child: child,
      ),
    );
  }

  Widget avatar(double maxWidth, double maxHeight) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallView = maxHeight < screenSize.height / 2;
    final avatarSize =
        isSmallView ? Size(110.zR, 110.zR) : Size(258.zR, 258.zR);

    var sizedWidth = widget.avatarConfig?.size?.width ?? avatarSize.width;
    var sizedHeight = widget.avatarConfig?.size?.height ?? avatarSize.width;
    if (sizedWidth > maxWidth) {
      sizedWidth = maxWidth;
    }
    if (sizedHeight > maxHeight) {
      sizedHeight = maxHeight;
    }

    String total = '0';

    return Positioned(
      top: getAvatarTop(maxWidth, maxHeight, sizedHeight),
      left: RoomData.instance.kLayoutMode == LayoutMode.seats8 && !isInPip.value
          ? getAvatarPos()
          : (maxWidth - sizedWidth) / 2,
      child: RoomData.instance.kLayoutMode == LayoutMode.seats8 &&
              !isInPip.value
          ? Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: sizedWidth,
                  height: sizedHeight,
                  child: ZegoAvatar(
                    avatarSize: widget.avatarConfig?.size ?? avatarSize,
                    user: widget.user,
                    showAvatar: widget.avatarConfig?.showInAudioMode ?? true,
                    showSoundLevel:
                        widget.avatarConfig?.showSoundWavesInAudioMode ?? true,
                    avatarBuilder: widget.avatarConfig?.builder,
                    soundLevelSize: widget.avatarConfig?.size,
                    soundLevelColor: widget.avatarConfig?.soundWaveColor,
                  ),
                ),
                if ((widget.user?.id ?? '').isNotEmpty)
                  Positioned(
                    top: 0.h,
                    left: -5.w,
                    right: -5.w,
                    bottom: 5.h,
                    child: UsersCache()
                                    .getUser(int.parse(widget.user?.id ?? ""))
                                    ?.frame
                                    ?.endsWith('png') ==
                                true ||
                            UsersCache()
                                    .getUser(int.parse(widget.user?.id ?? ""))
                                    ?.frame
                                    ?.endsWith('gif') ==
                                true
                        ? ImageViewWidget(
                            url: UsersCache()
                                    .getUser(int.parse(widget.user?.id ?? ""))
                                    ?.frame ??
                                "",
                            isFromRoom: true,
                            height: 90.h,
                            radius: 50,
                            boxFit: BoxFit.scaleDown,
                          )
                        : CacheSvgaWidget(
                            url: UsersCache()
                                    .getUser(int.parse(widget.user?.id ?? ""))
                                    ?.frame ??
                                "",
                            height: 120.h,
                            boxFit: BoxFit.scaleDown,
                          ),
                  ),
                if ((widget.user?.id ?? '').isNotEmpty)
                  ValueListenableBuilder<bool>(
                      valueListenable: ZegoUIKit()
                          .getMicrophoneStateNotifier(widget.user!.id),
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
                                    color: ColorManager.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Image.asset(
                                    AssetsManager.muteUser,
                                    color: ColorManager.red,
                                    scale: 7,
                                  ),
                                ),
                              );
                      }),
                Positioned(
                  bottom: 0,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: RoomData.instance.isCharismaVisible,
                    builder: (context, isShowCharisma, _) {
                      return isShowCharisma
                          ? BlocBuilder<CharismaBloc, CharismaState>(
                              bloc: di<CharismaBloc>(),
                              builder: (context, state) {
                                if (state.reqStateExtraData.isLoaded &&
                                    state.data != null) {
                                  for (int i = 0;
                                      i < (state.data?.length ?? 0);
                                      i++) {
                                    if (state.data![i].userId.toString() ==
                                        widget.user?.id.toString()) {
                                      total = state.data![i].total.toString();
                                    }
                                  }
                                }
                                if (state.reqStateExtraData.isLoaded ||
                                    state.reqStateStart.isLoaded) {
                                  if (state.data != null) {
                                    for (int i = 0;
                                        i < (state.data?.length ?? 0);
                                        i++) {
                                      if (state.data?[i].userId.toString() ==
                                          widget.user?.id.toString()) {
                                        total = state.data![i].total.toString();
                                      }
                                    }
                                  }
                                  return Container(
                                    padding: context.paddingSymmetric(
                                      horizontal: 5,
                                    ),
                                    decoration: BoxDecoration(
                                        color: ColorManager.white.withAlpha(70),
                                        borderRadius: 15.radius),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          CupertinoIcons.heart_fill,
                                          color: ColorManager.redIcons,
                                          size: 10,
                                        ),
                                        SizedBox(width: 5.zW),
                                        Text(
                                          textAlign: TextAlign.center,
                                          Methods()
                                              .convertToAbbreviatedString(
                                                  int.parse(total))
                                              .toString(),
                                          style: context.bodyMedium
                                              .size(10)
                                              .w600
                                              .colorExt(
                                                ColorManager.whiteColor,
                                              )
                                              .copyWith(height: 0.9),
                                        ),
                                      ],
                                    ),
                                  );
                                } else {
                                  return const SizedBox();
                                }
                              },
                            )
                          : (widget.user?.id ?? '').isNotEmpty
                              ? ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: 70.w,
                                    minWidth: 1.w,
                                  ),
                                  child: TextScroll(
                                    widget.user?.name ?? "",
                                    velocity: const Velocity(
                                      pixelsPerSecond: Offset(50, 0),
                                    ),
                                    pauseBetween:
                                        const Duration(milliseconds: 1000),
                                    style: TextStyle(
                                      fontSize: 8.sp,
                                      fontWeight: FontWeight.w600,
                                      color: UsersCache()
                                                      .getUser(int.parse(
                                                          widget.user?.id ??
                                                              ""))
                                                      ?.vipColorName !=
                                                  null &&
                                              (UsersCache()
                                                          .getUser(int.parse(
                                                              widget.user?.id ??
                                                                  ""))
                                                          ?.vipColorName ??
                                                      '')
                                                  .isNotEmpty
                                          ? Color(
                                              int.parse(
                                                (UsersCache()
                                                            .getUser(int.parse(
                                                                widget.user
                                                                        ?.id ??
                                                                    ""))
                                                            ?.vipColorName ??
                                                        '')
                                                    .replaceFirst('#', '0xff'),
                                              ),
                                            )
                                          : ColorManager.white,
                                    ),
                                  ),
                                )
                              : const SizedBox();
                    },
                  ),
                ),
              ],
            )
          : SizedBox(
              width: sizedWidth,
              height: sizedHeight,
              child: ZegoAvatar(
                avatarSize: widget.avatarConfig?.size ?? avatarSize,
                user: widget.user,
                showAvatar: widget.avatarConfig?.showInAudioMode ?? true,
                showSoundLevel:
                    widget.avatarConfig?.showSoundWavesInAudioMode ?? true,
                avatarBuilder: widget.avatarConfig?.builder,
                soundLevelSize: widget.avatarConfig?.size,
                soundLevelColor: widget.avatarConfig?.soundWaveColor,
              ),
            ),
    );
  }

  double getAvatarPos() {
    if (widget.extraInfo!['index'] == 0) {
      return 40.zR;
    } else if (widget.extraInfo!['index'] == 1) {
      return 10.zR;
    } else if (widget.extraInfo!['index'] == 2) {
      return 40.zR;
    } else if (widget.extraInfo!['index'] == 3) {
      return 15.zR;
    } else if (widget.extraInfo!['index'] == 4) {
      return 40.zR;
    } else if (widget.extraInfo!['index'] == 5) {
      return 35.zR;
    } else if (widget.extraInfo!['index'] == 6) {
      return 50.zR;
    } else if (widget.extraInfo!['index'] == 7) {
      return 40.zR;
    } else {
      return 0.zR;
    }
  }

  double getAvatarTop(double maxWidth, double maxHeight, double avatarHeight) {
    switch (
        widget.avatarConfig?.verticalAlignment ?? ZegoAvatarAlignment.center) {
      case ZegoAvatarAlignment.center:
        return (maxHeight - avatarHeight) / 2;
      case ZegoAvatarAlignment.start:
        return 0.zR; //  sound level height
      case ZegoAvatarAlignment.end:
        return maxHeight - avatarHeight;
    }
  }
}
