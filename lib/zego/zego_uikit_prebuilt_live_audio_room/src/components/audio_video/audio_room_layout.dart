// Flutter imports:

import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/components/audio_video/defines.dart';

/// @nodoc
const layoutGridItemIndexKey = 'index';

/// @nodoc
/// picture in picture layout
class ZegoLiveAudioRoomLayout extends StatefulWidget {
  const ZegoLiveAudioRoomLayout({
    super.key,
    required this.userList,
    required this.layoutConfig,
    this.avatarBuilder,
    this.backgroundColor,
    this.borderRadius,
    this.showSoundWavesInAudioMode = true,
    this.soundWaveColor,
    this.usersItemIndex = const {},
    this.foregroundBuilder,
    this.backgroundBuilder,
  });

  final List<ZegoUIKitUser> userList;
  final Map<String, int> usersItemIndex; //  map<user id, item index>
  final ZegoLiveAudioRoomLayoutConfig layoutConfig;

  final Color? backgroundColor;
  final double? borderRadius;
  final bool showSoundWavesInAudioMode;
  final Color? soundWaveColor;

  final ZegoAudioVideoViewForegroundBuilder? foregroundBuilder;
  final ZegoAudioVideoViewBackgroundBuilder? backgroundBuilder;
  final ZegoAvatarBuilder? avatarBuilder;

  @override
  State<ZegoLiveAudioRoomLayout> createState() =>
      _ZegoLiveAudioRoomLayoutState();
}

/// @nodoc
class _ZegoLiveAudioRoomLayoutState extends State<ZegoLiveAudioRoomLayout> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final users = List<ZegoUIKitUser?>.from(widget.userList);

    /// fill empty cell
    final totalCount = widget.layoutConfig.rowConfigs.fold<int>(
      0,
      (previousTotalCount, rowConfig) => previousTotalCount + rowConfig.count,
    );
    for (var diff = totalCount - users.length; diff > 0; diff--) {
      users.add(null);
    }

    /// swap users if specify the user cell index
    widget.usersItemIndex.forEach((targetUserID, targetItemIndex) {
      final targetUserCurrentIndex =
          users.indexWhere((user) => user?.id == targetUserID);
      if (-1 == targetUserCurrentIndex) {
        return;
      }

      if (targetUserCurrentIndex != targetItemIndex) {
        final targetUser = users[targetUserCurrentIndex];
        users[targetUserCurrentIndex] = users[targetItemIndex];
        users[targetItemIndex] = targetUser;
      }
    });

    var baseIndex = 0;
    var currentRowIndex = -1;

    double getHight() {
      if (currentRowIndex == 0) {
        return 0;
      } else if (currentRowIndex == 1) {
        return 45.zR;
      } else if (currentRowIndex == 2) {
        return 95.zR;
      } else {
        return 110.zR;
      }
    }

    return RoomData.instance.kLayoutMode == LayoutMode.seats8
        ? Stack(
            children: widget.layoutConfig.rowConfigs
                .map((ZegoLiveAudioRoomLayoutRowConfig rowConfig) {
              final rowUsers = users.sublist(0, rowConfig.count);
              users.removeRange(0, rowConfig.count);

              currentRowIndex += 1;
              final topPadding = currentRowIndex * getHight();

              final rowWidget = Container(
                width: double.infinity,
                padding: EdgeInsets.only(top: topPadding),
                child: Row(
                  mainAxisAlignment: getRowAlignment(rowConfig.alignment),
                  children: getRowChildren(
                      rowUsers, rowConfig, baseIndex, currentRowIndex),
                ),
              );

              baseIndex += rowConfig.count;

              return rowWidget;
            }).toList(),
          )
        : Column(
            children: widget.layoutConfig.rowConfigs
                .map((ZegoLiveAudioRoomLayoutRowConfig rowConfig) {
              final rowUsers = users.sublist(0, rowConfig.count);
              users.removeRange(0, rowConfig.count);

              currentRowIndex += 1;
              final addMargin =
                  currentRowIndex < (widget.layoutConfig.rowConfigs.length - 1);
              final rowWidget = Container(
                margin: addMargin
                    ? EdgeInsets.only(
                        bottom: widget.layoutConfig.rowSpacing.toDouble(),
                      )
                    : null,
                child: Row(
                  mainAxisAlignment: getRowAlignment(rowConfig.alignment),
                  children: getRowChildren(
                      rowUsers, rowConfig, baseIndex, currentRowIndex),
                ),
              );

              baseIndex += rowConfig.count;

              return rowWidget;
            }).toList(),
          );
  }

  List<Widget> getRowChildren(
    List<ZegoUIKitUser?> users,
    ZegoLiveAudioRoomLayoutRowConfig rowConfig,
    int baseIndex,
    int rowIndex,
  ) {
    final children = List<Widget>.generate(
      rowConfig.count,
      (int index) {
        final targetUser = users.elementAt(index);
        final vipColor =
            UsersCache().getUser(int.parse(targetUser?.id ?? "0"))?.vipColor;
        return SizedBox(
          width: RoomData.instance.kLayoutMode == LayoutMode.seats8
              ? 200.zR
              : seatItemWidth,
          height: RoomData.instance.kLayoutMode == LayoutMode.seats8
              ? 190.zR
              : seatItemHeight,
          child: ZegoAudioVideoView(
            user: targetUser,
            borderRadius: widget.borderRadius,
            borderColor: ColorManager.transparent,
            extraInfo: {layoutGridItemIndexKey: baseIndex + index},
            foregroundBuilder: widget.foregroundBuilder,
            backgroundBuilder: widget.backgroundBuilder,
            avatarConfig: ZegoAvatarConfig(
              showInAudioMode: true,
              showSoundWavesInAudioMode: widget.showSoundWavesInAudioMode,
              builder: widget.avatarBuilder,
              soundWaveColor: (() {
                Color soundWaveColor() {
                  final isValidColor = vipColor != null &&
                      vipColor.isNotEmpty &&
                      vipColor.toLowerCase() != 'null' &&
                      vipColor.startsWith('#');

                  if (isValidColor) {
                    try {
                      return Color(
                          int.parse(vipColor.replaceFirst('#', '0xff')));
                    } catch (_) {
                      return widget.soundWaveColor ?? const Color(0xFF2254F6);
                    }
                  }

                  return widget.soundWaveColor ?? const Color(0xFF2254F6);
                }

                return soundWaveColor();
              }()),
              size: Size(
                RoomData.instance.kLayoutMode == LayoutMode.seats8
                    ? 80.zR
                    : seatIconWidth,
                RoomData.instance.kLayoutMode == LayoutMode.seats8
                    ? 120.zR
                    : seatIconHeight,
              ),
              verticalAlignment: ZegoAvatarAlignment.start,
            ),
          ),
        );
      },
    );

    if (children.isEmpty) {
      return children;
    }

    if (RoomData.instance.kLayoutMode == LayoutMode.seats8) {
      // Define spacing based on the row index
      double getRowSpacing(int rowIndex) {
        switch (rowIndex) {
          case 0:
            return 0; // Spacing for the first row
          case 1:
            return 260.zR; // Spacing for the second row
          case 2:
            return 300.zR; // Spacing for the third row
          case 3:
            return 350.zR; // Spacing for the fourth row
          default:
            return 0; // Default spacing
        }
      }

      // Add spacing between all items in the row
      final spacedChildren = <Widget>[];
      for (int i = 0; i < children.length; i++) {
        spacedChildren.add(children[i]);
        if (i < children.length - 1) {
          spacedChildren.add(SizedBox(width: getRowSpacing(rowIndex)));
        }
      }

      return spacedChildren;
    } else {
      if ([
        ZegoLiveAudioRoomLayoutAlignment.start,
        ZegoLiveAudioRoomLayoutAlignment.end,
        //ZegoLiveAudioRoomLayoutAlignment.center,
      ].contains(rowConfig.alignment)) {
        final rowSpaceIndexes = List<int>.generate(children.length, (i) => i)
          ..removeAt(0);
        for (final rowSpaceIndex in rowSpaceIndexes.reversed) {
          children.insert(
            rowSpaceIndex,
            SizedBox(
              width: rowConfig.seatSpacing.toDouble(),
            ),
          );
        }
      }

      return children;
    }
  }

  MainAxisAlignment getRowAlignment(
      ZegoLiveAudioRoomLayoutAlignment alignment) {
    switch (alignment) {
      case ZegoLiveAudioRoomLayoutAlignment.start:
        return MainAxisAlignment.start;
      case ZegoLiveAudioRoomLayoutAlignment.end:
        return MainAxisAlignment.end;
      case ZegoLiveAudioRoomLayoutAlignment.center:
        return MainAxisAlignment.center;
      case ZegoLiveAudioRoomLayoutAlignment.spaceBetween:
        return MainAxisAlignment.spaceBetween;
      case ZegoLiveAudioRoomLayoutAlignment.spaceAround:
        return MainAxisAlignment.spaceAround;
      case ZegoLiveAudioRoomLayoutAlignment.spaceEvenly:
        return MainAxisAlignment.spaceEvenly;
    }
  }
}
