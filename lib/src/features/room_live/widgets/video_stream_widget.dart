import 'package:general/src/core/index.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';
import 'package:general/src/features/room_live/widgets/muted_widget.dart';
import 'package:general/src/features/room/room.dart';

class VideoStreamWidget extends StatelessWidget {
  final bool isHost;

  const VideoStreamWidget({super.key, required this.isHost});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<int>>(
      valueListenable: MainController.mutedVideoUsers,
      builder: (context, mutedUsers, _) {
        final ownerId = RoomData.instance.room.ownerId;

        if (mutedUsers.contains(ownerId)) {
          return const MutedWidget();
        }

        return isHost ? const HostVideoView() : const GuestVideoView();
      },
    );
  }
}

class HostVideoView extends StatelessWidget {
  const HostVideoView({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Widget>(
      valueListenable: ZegoController.localView,
      builder: (context, view, _) {
        return view == Container()
            ? const Center(child: LoadingWidget())
            : view;
      },
    );
  }
}

class GuestVideoView extends StatelessWidget {
  const GuestVideoView({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Map<int, Widget>>>(
      valueListenable: ZegoController.remoteViews,
      builder: (context, remoteViews, _) {
        final userId = RoomData.instance.room.ownerId;
        final userView = remoteViews
            .firstWhere(
              (map) => map.containsKey(userId),
              orElse: () => {},
            )
            .values
            .firstOrNull;

        if (userView == null) {
          return const LoadingVideoPlaceholder();
        }

        return userView;
      },
    );
  }
}

class LoadingVideoPlaceholder extends StatelessWidget {
  const LoadingVideoPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentDirectional.center,
      children: [
        ImageViewWidget(
          url: RoomData.instance.room.roomCover ??
              RoomData.instance.room.ownerImage ??
              '',
          boxFit: BoxFit.cover,
          width: ScreenUtil().screenWidth,
          height: ScreenUtil().screenHeight,
        ),
        const LoadingWidget(),
      ],
    );
  }
}
