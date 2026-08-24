part of 'package:general/reels_viewer/src/reels_viewer.dart';

class _ReelsWidget extends StatefulWidget {
  final VideoPlayerController? controller;
  final ReelsEntity reelData;
  final ReelViewerBloc reelViewerBloc;
  final int reelIndex;
  final ReelsType reelsType;

  const _ReelsWidget({
    required this.controller,
    required this.reelData,
    required this.reelViewerBloc,
    required this.reelIndex,
    required this.reelsType,
  });

  @override
  State<_ReelsWidget> createState() => _ReelsWidgetState();
}

class _ReelsWidgetState extends State<_ReelsWidget> {
  @override
  void initState() {
    super.initState();
    widget.reelViewerBloc.add(PlayReelEvent());
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    if (controller == null || !controller.value.isInitialized) {
      return Stack(
        children: [
          widget.reelData.subFrame != null &&
                  widget.reelData.subFrame?.isNotEmpty == true
              ? Positioned.fill(
                  child: ImageViewWidget(
                    url: widget.reelData.subFrame ?? "",
                    boxFit: BoxFit.contain,
                  ),
                )
              : Positioned.fill(
                  child: ImageWidget(
                    image: AssetsManager.reelPlaceholder,
                    boxFit: BoxFit.contain,
                    height: ScreenUtil().screenHeight,
                    width: ScreenUtil().screenWidth,
                  ),
                ),
          const Center(child: LoadingView()),
        ],
      );
    }

    return BlocListener<ReelViewerBloc, ReelViewerState>(
      bloc: widget.reelViewerBloc,
      listener: (context, state) {
        final isPlaying = state.isPlaying;

        if (isPlaying && !controller.value.isPlaying) {
          controller.play();
        } else if (!isPlaying && controller.value.isPlaying) {
          controller.pause();
        }
      },
      child: BlocBuilder<ReelViewerBloc, ReelViewerState>(
        bloc: widget.reelViewerBloc,
        builder: (context, state) {
          final isPlaying = state.isPlaying;

          return GestureDetector(
            onTap: () {
              widget.reelViewerBloc.add(
                isPlaying ? PauseReelEvent() : PlayReelEvent(),
              );
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                AspectRatio(
                  aspectRatio: controller.value.aspectRatio,
                  child: VideoPlayer(controller),
                ),
                if (!isPlaying)
                  Align(
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: ColorManager.offWhite.withValues(alpha: 0.6),
                      size: 90.w,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
