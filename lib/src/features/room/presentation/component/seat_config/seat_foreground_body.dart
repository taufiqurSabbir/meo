import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/charisma/bloc/charisma_bloc.dart';
import 'package:general/src/features/room/room.dart';
import 'package:collection/collection.dart';

class SeatForeground extends StatelessWidget {
  final Map<dynamic, dynamic> extraInfo;
  final ZegoUIKitUser? user;
  final String ownerId;

  const SeatForeground({
    super.key,
    required this.extraInfo,
    required this.user,
    required this.ownerId,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEmpty = user?.id == null || user?.id == '';
    final int id = int.tryParse(user?.id ?? "") ?? 0;
    // final cachedUser = isEmpty ? null : UsersCache().getUser(id);

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // ================== Empty Seat ==================
        if (isEmpty) _EmptySeat(extraInfo: extraInfo),

        // ================== Frame / Avatar ==================
        if (user?.inRoomAttributes.value['fr'] != null &&
            user?.inRoomAttributes.value['fr'] != "" &&
            RoomData.instance.kLayoutMode != LayoutMode.seats8)
          Positioned(
            top: 0.h,
            left: -5.w,
            right: -5.w,
            bottom: 20.h,
            child:
                Methods().isSvgaFile(user?.inRoomAttributes.value['fr'] ?? "")
                    ? CacheSvgaWidget(
                        key: ValueKey("frame_$id"),
                        url: user?.inRoomAttributes.value['fr'] ?? "",
                        height: 90.h,
                        boxFit: BoxFit.scaleDown,
                      )
                    : ImageViewWidget(
                        key: ValueKey("frame_$id"),
                        url: user?.inRoomAttributes.value['fr'] ?? "",
                        isFromRoom: true,
                        height: 90.h,
                        radius: 50,
                        boxFit: BoxFit.scaleDown,
                      ),
          ),

        // ================== Charisma Overlay ==================
        if (RoomData.instance.kLayoutMode != LayoutMode.seats8)
          ValueListenableBuilder<bool>(
            valueListenable: RoomData.instance.isCharismaVisible,
            builder: (context, value, _) {
              return Positioned(
                bottom: value ? 1.0.h : 8.0.h,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    TextScroll(
                      user?.name ?? "",
                      velocity: const Velocity(pixelsPerSecond: Offset(50, 0)),
                      pauseBetween: const Duration(milliseconds: 1000),
                      style: context.bodyMedium.size(8).w600.colorExt(
                            (user?.inRoomAttributes.value['cn'] ?? '')
                                    .isNotEmpty
                                ? Color(int.parse(
                                    (user?.inRoomAttributes.value['cn'] ?? '')
                                        .replaceAll('#', '0xff')))
                                : ColorManager.white,
                          ),
                    ),
                    if (value)
                      BlocSelector<CharismaBloc, CharismaState, String>(
                        bloc: di<CharismaBloc>(),
                        selector: (state) {
                          CharismaModel? userData;
                          userData = state.data?.firstWhereOrNull(
                            (element) =>
                                element.userId.toString() ==
                                user?.id.toString(),
                          );
                          return '${userData?.total ?? "0"}';
                        },
                        builder: (context, total) {
                          return Container(
                            margin: EdgeInsets.only(top: 2.5.h),
                            padding: context.paddingSymmetric(horizontal: 5),
                            decoration: BoxDecoration(
                              color: ColorManager.white.withAlpha(70),
                              borderRadius: 15.radius,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  CupertinoIcons.heart_fill,
                                  color: ColorManager.redIcons,
                                  size: 10,
                                ),
                                5.wBox,
                                Text(
                                  '${double.parse(total).toInt()}',
                                  style: context.bodyMedium
                                      .size(10)
                                      .w600
                                      .colorExt(ColorManager.white)
                                      .copyWith(height: 0.9),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          ),

        // ================== Mic State ==================
        if (user?.id != "" &&
            RoomData.instance.kLayoutMode != LayoutMode.seats8)
          _MicState(userId: "${user?.id}"),

        // ================== Emoji Overlay ==================
        _EmojiOverlay(
          userId: "${user?.id ?? id}",
          isExistFrame: user?.inRoomAttributes.value['fr'] != null &&
              user?.inRoomAttributes.value['fr'] != "",
        ),
      ],
    );
  }
}

// ================== EMPTY SEAT ==================
class _EmptySeat extends StatelessWidget {
  final Map<dynamic, dynamic> extraInfo;

  const _EmptySeat({required this.extraInfo});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          55.hBox,
          Text(
            "No.${extraInfo['index'] + 1}",
            textAlign: TextAlign.center,
            style:
                context.bodyMedium.size(12).w400.colorExt(ColorManager.white),
          ),
        ],
      ),
    );
  }
}

// ================== Mic STATE ==================
class _MicState extends StatelessWidget {
  final String userId;
  const _MicState({required this.userId});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 30.h,
      right: 12.5.w,
      child: ValueListenableBuilder<bool>(
        valueListenable: ZegoUIKit().getMicrophoneStateNotifier(userId),
        builder: (context, micEnabled, _) {
          return (!micEnabled)
              ? Container(
                  width: 15.w,
                  height: 15.h,
                  decoration: const BoxDecoration(
                    color: ColorManager.white,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    AssetsManager.muteUser,
                    color: ColorManager.redIcons,
                    scale: 7,
                  ),
                )
              : const SizedBox();
        },
      ),
    );
  }
}

// ================== Emoji Overlay ==================
class _EmojiOverlay extends StatelessWidget {
  final String userId;
  final bool isExistFrame;
  const _EmojiOverlay({required this.userId, required this.isExistFrame});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: isExistFrame ? -5.h : 10.h,
      left: -5.w,
      right: -5.w,
      child: ValueListenableBuilder<int>(
        valueListenable: EmojieController.updateEmojie,
        builder: (context, _, __) {
          final emoji = EmojieController.emojies.value[userId]?.emojie;
          if (emoji == null) return const SizedBox();

          return Methods().isSvgaFile(emoji)
              ? CacheSvgaWidget(
                  url: emoji,
                  height: isExistFrame ? 110.h : 90.h,
                  width: isExistFrame ? 110.w : 90.w,
                )
              : ImageViewWidget(
                  isFromRoom: true,
                  url: emoji,
                  height: isExistFrame ? 110.h : 90.h,
                  width: isExistFrame ? 110.w : 90.w,
                  radius: 50,
                  boxFit: BoxFit.scaleDown,
                );
        },
      ),
    );
  }
}
