import 'dart:ui';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room/room.dart';

class PausedLiveOverlay extends StatelessWidget {
  const PausedLiveOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ValueListenableBuilder<bool>(
        valueListenable: MainController.callState,
        builder: (context, isPaused, _) {
          if (!isPaused) return const SizedBox.shrink();

          return const BlurredPauseScreen();
        },
      ),
    );
  }
}

class BlurredPauseScreen extends StatelessWidget {
  const BlurredPauseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ScreenUtil().screenWidth,
      height: ScreenUtil().screenHeight,
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          ImageViewWidget(
            url: RoomData.instance.room.roomCover ?? '',
            width: ScreenUtil().screenWidth,
            height: ScreenUtil().screenHeight,
            boxFit: BoxFit.cover,
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              color: Colors.black.withOpacity(0.3),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(AssetsManager.breakIcon),
              SizedBox(height: 10.h),
              Text(
                StringManager.livePaused.tr(),
                style: TextStyle(color: Colors.white, fontSize: 16.sp),
              ),
              Text(
                StringManager.theCreatorWillBeBackSoon.tr(),
                style: TextStyle(color: Colors.white, fontSize: 16.sp),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class InitializingEngineOverlay extends StatelessWidget {
  const InitializingEngineOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: MainController.isEngineInitialized,
      builder: (context, isInitialized, _) {
        return ValueListenableBuilder<Set<int>>(
          valueListenable: MainController.mutedVideoUsers,
          builder: (context, mutedUsers, _) {
            final shouldShow = !isInitialized &&
                !MainController.isHost &&
                !mutedUsers.contains(RoomData.instance.room.ownerId);

            if (!shouldShow) return const SizedBox.shrink();

            return const BlurredLoadingScreen();
          },
        );
      },
    );
  }
}

class BlurredLoadingScreen extends StatelessWidget {
  const BlurredLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageViewWidget(
          url: RoomData.instance.room.roomCover ?? '',
          boxFit: BoxFit.cover,
        ),
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: Colors.black.withOpacity(0.3),
          ),
        ),
        const Center(child: LoadingWidget()),
      ],
    );
  }
}
