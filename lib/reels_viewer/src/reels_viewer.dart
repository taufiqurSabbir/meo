import 'package:general/reels_viewer/reels_viewer.dart';

part 'components/animated_like.dart';
part 'components/reel_actions_widget.dart';
part 'components/reels_widget.dart';
part 'components/user_info_widget.dart';
part 'widgets/action_widget.dart';
part 'widgets/count_widget.dart';
part 'widgets/reel_description_widget.dart';

class ReelsViewer extends StatefulWidget {
  final List<ReelsEntity> reelList;
  final Function(ReelsEntity)? onClickCommentIcon;
  final Function(ReelsEntity)? onClickShareIcon;
  final Function(ReelsEntity)? onLike;
  final Function(ReelsEntity)? onUnLike;
  final Function(ReelsEntity)? onClickUserImage;
  final Function(ReelsEntity)? onFollow;
  final Function(ReelsEntity)? onUnFollow;
  final bool isSharedReel;
  final ReelsType filter;
  final String? userId;
  final GetReelsBloc getReelsBloc;
  final ReelViewerBloc? reelsViewerBloc;

  const ReelsViewer({
    super.key,
    required this.reelList,
    required this.filter,
    required this.getReelsBloc,
    this.onClickCommentIcon,
    this.onClickShareIcon,
    this.onLike,
    this.onUnLike,
    this.onClickUserImage,
    this.onFollow,
    this.onUnFollow,
    this.userId,
    this.reelsViewerBloc,
    this.isSharedReel = false,
  });

  @override
  State<ReelsViewer> createState() => ReelsViewerState();
}

class ReelsViewerState extends State<ReelsViewer> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      widget.reelsViewerBloc?.add(PauseReelEvent());
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    return "${twoDigits(duration.inMinutes)}:${twoDigits(duration.inSeconds.remainder(60))}";
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetReelsBloc, GetReelsState>(
      bloc: widget.getReelsBloc,
      builder: (context, state) {
        final reels = widget.filter == ReelsType.following
            ? state.followingReelsList.toList()
            : widget.filter == ReelsType.myReels
                ? state.myReelsList.toList()
                : state.reelsList.toList();

        final controllers = widget.filter == ReelsType.following
            ? state.followingVideoControllers
            : widget.filter == ReelsType.myReels
                ? state.myReelsVideoControllers
                : state.videoControllers;

        final position = widget.filter == ReelsType.following
            ? state.followingVideoPosition
            : widget.filter == ReelsType.myReels
                ? state.myReelsVideoPosition
                : state.videoPosition;

        final duration = widget.filter == ReelsType.following
            ? state.followingVideoDuration
            : widget.filter == ReelsType.myReels
                ? state.myReelsVideoDuration
                : state.videoDuration;

        final scrollController = widget.filter == ReelsType.following
            ? state.followingScrollCtrl
            : widget.filter == ReelsType.myReels
                ? state.myReelsScrollCtrl
                : state.scrollCtrl;

        return Scaffold(
          backgroundColor: ColorManager.black,
          body: PageView.builder(
            controller: scrollController,
            itemCount: reels.length,
            scrollDirection: Axis.vertical,
            onPageChanged: (index) {
              widget.reelsViewerBloc?.add(ChangeActiveReelEvent(index, widget.filter));
              widget.getReelsBloc.add(PageChangedEvent(index, widget.filter, false));
            },
            itemBuilder: (context, index) {
              final reel = reels[index];
              return GestureDetector(
                onDoubleTap: () {
                  if (reel.isLiked == false) {
                    widget.onLike?.call(reel);
                  }
                  widget.getReelsBloc.add(AnimateLikeEvent(index, widget.filter));
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _ReelsWidget(
                      reelViewerBloc: widget.reelsViewerBloc!,
                      reelData: reel,
                      reelIndex: index,
                      reelsType: widget.filter,
                      controller: controllers[index],
                    ),
                    if (!state.isCommentsOpened)
                      BlocBuilder<ReelViewerBloc, ReelViewerState>(
                        bloc: widget.reelsViewerBloc,
                        builder: (context, viewerState) {
                          return _buildSlider(position, duration, viewerState, state);
                        },
                      ),
                    if (!state.isCommentsOpened && !state.isSeeking) ...[
                      PositionedDirectional(
                        bottom: 10,
                        start: 0,
                        child: _ReelUserInfo(
                          height: state.height ?? 0,
                          readMore: state.readMore,
                          onTapFollow: () {
                            widget.getReelsBloc.add(ToggleFollowEvent(index, widget.filter));
                            widget.onFollow?.call(reel);
                          },
                          onUserTap: () => widget.onClickUserImage?.call(reel),
                          reelsEntity: reel,
                        ),
                      ),
                      PositionedDirectional(
                        bottom: 10,
                        end: 0,
                        child: _ReelActionsWidget(
                          reelsEntity: reel,
                          onTapFollow: () {
                            widget.getReelsBloc.add(ToggleFollowEvent(index, widget.filter));
                            if (reel.user?.isFollow != true) widget.onFollow?.call(reel);
                          },
                          onUserTap: () => widget.onClickUserImage?.call(reel),
                          onLike: () {
                            widget.getReelsBloc.add(ToggleLikeEvent(index, widget.filter));
                            reel.isLiked == true
                                ? widget.onLike?.call(reel)
                                : widget.onUnLike?.call(reel);
                          },
                          onClickComment: () => widget.onClickCommentIcon?.call(reel),
                          onClickShare: () => widget.onClickShareIcon?.call(reel),
                        ),
                      ),
                      Align(
                        alignment: Alignment.center,
                        child: _AnimatedLikeWidget(
                          likeWidth: state.likeWidth,
                          likeHeight: state.likeHeight,
                        ),
                      )
                    ]
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSlider(Duration position, Duration duration, ReelViewerState viewerState, GetReelsState state) {
    return Positioned(
      bottom: -15,
      child: Column(
        children: [
          if (state.isSeeking)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  TextWidget(
                    _formatDuration(position),
                    style: context.bodyMedium.bold.size(20).colorExt(ColorManager.whiteColor),
                  ),
                  TextWidget(" / ", style: context.bodyMedium.bold.size(16).colorExt(ColorManager.whiteColor)),
                  TextWidget(
                    _formatDuration(duration),
                    style: context.bodyMedium.bold.size(20).colorExt(ColorManager.greyTextColor),
                  ),
                ],
              ),
            ),
          SizedBox(
            width: ScreenUtil().screenWidth + 30.w,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: state.isSeeking ? 8 : 2,
                thumbShape: RectangularSliderThumb(
                  thumbWidth: state.isSeeking ? 12 : 8,
                  thumbHeight: state.isSeeking ? 18 : 8,
                ),
                thumbColor: viewerState.isPlaying == false || state.isSeeking
                    ? ColorManager.white
                    : ColorManager.idGreyColor,
              ),
              child: Slider(
                min: 0,
                max: duration.inSeconds.toDouble(),
                value: position.inSeconds.clamp(0, duration.inSeconds).toDouble(),
                activeColor: ColorManager.idGreyColor,
                inactiveColor: ColorManager.grayMouce,
                onChanged: (value) {
                  final pos = Duration(seconds: value.toInt());
                  widget.getReelsBloc.add(SeekVideoEvent(pos, widget.filter));
                },
                onChangeEnd: (_) => widget.getReelsBloc.add(const UpdateIsSeekEvent(false)),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class RectangularSliderThumb extends SliderComponentShape {
  final double thumbWidth;
  final double thumbHeight;

  RectangularSliderThumb({this.thumbWidth = 8, this.thumbHeight = 20});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => Size(thumbWidth, thumbHeight);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;
    final Paint paint = Paint()
      ..color = sliderTheme.thumbColor ?? Colors.white
      ..style = PaintingStyle.fill
      ..strokeWidth = 2.0;

    final Rect thumbRect = Rect.fromCenter(
      center: center,
      width: thumbWidth.w,
      height: thumbHeight.h,
    );

    final RRect roundedThumb = RRect.fromRectAndRadius(thumbRect, Radius.circular(4.w));
    canvas.drawRRect(roundedThumb, paint);
  }
}