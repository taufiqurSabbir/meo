part of 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';

class _MessageVideoWidget extends StatefulWidget {
  const _MessageVideoWidget({
    required this.entity,
    required this.params,
    required this.isLastMessage,
  });

  final MessagesEntity entity;
  final MessagesParameter params;
  final bool isLastMessage;

  @override
  State<_MessageVideoWidget> createState() => MessageVideoWidgetState();
}

class MessageVideoWidgetState extends State<_MessageVideoWidget> {
  VideoPlayerController? _controller;
  static Map<String, int> currentTime = {};
  static ValueNotifier<Map<int, double>> videoProgressNotifier = ValueNotifier({});
  late ValueNotifier<bool> isPlaying;
  late ValueNotifier<double> videoSeeker;

  // late ValueNotifier<Duration> videoDuration;
  // late Duration videoDuration;

  void _openFullScreenVideo() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: (0.9)),
      builder: (context) {
        _playVideoWithDelay();
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.black,
              insetPadding: EdgeInsets.zero,
              child: PopScope(
                canPop: false,
                onPopInvokedWithResult: (didPop, result) async {
                  if (didPop) return;
                  bool shouldPop = await _handleWillPop();
                  if (shouldPop) {
                    Navigator.of(context).pop(result);
                  }
                },
                child: Stack(
                  children: [
                    // Fullscreen Video Player
                    if (_controller != null && _controller!.value.isInitialized)
                      GestureDetector(
                        onTap: _toggleVideoPlayback,
                        child: SizedBox.expand(
                          // This makes the video take the full screen
                          child: FittedBox(
                            fit: BoxFit.cover,
                            // Adjust to maintain aspect ratio
                            child: SizedBox(
                              width: _controller!.value.size.width,
                              height: _controller!.value.size.height,
                              child: VideoPlayer(_controller!),
                            ),
                          ),
                        ),
                      ),

                    // Close Button
                    _buildCloseButton(),

                    // Play Button Overlay
                    _buildPlayButton(),
//make the slider take the whole screen later
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 20,
                      child: ValueListenableBuilder<double>(
                        valueListenable: videoSeeker,
                        builder: (context, value, child) {
                          return Row(
                            children: [
                              TextWidget(
                                Methods().formatDurationFromDouble(
                                    videoSeeker.value),
                                style: context.bodyMedium.w400.colorExt(
                                    ColorManager.whiteColor
                                        .withValues(alpha: (0.8))),
                              ),
                              Slider(
                                value: value,
                                min: 0,
                                max: _controller!.value.duration.inSeconds
                                    .toDouble(),
                                activeColor: ColorManager.primary,
                                inactiveColor:
                                    Colors.white.withValues(alpha: (0.5)),
                                onChanged: (newValue) {
                                  videoSeeker.value = newValue;
                                  _controller!.seekTo(
                                      Duration(seconds: newValue.toInt()));
                                },
                              ),
                              TextWidget(
                                Methods().formatDuration(
                                    widget.entity.albums?.duration ?? ''),
                                style: context.bodyMedium.w400.colorExt(
                                    ColorManager.whiteColor
                                        .withValues(alpha: (0.8))),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    isPlaying.value = true;
    //isPlaying.notifyListeners();
  }

  void _playVideoWithDelay() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_controller != null && _controller!.value.isInitialized) {
        _controller!.play();
      }
    });
  }

  Future<bool> _handleWillPop() async {
    _controller?.pause();
    _controller?.seekTo(Duration.zero);
    return true;
  }

  void _toggleVideoPlayback() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    if (_controller!.value.isBuffering) {
      Methods.printLog('Video is buffering, waiting...');
      return;
    }

    if (_controller!.value.isPlaying) {
      Methods.printLog('Pausing video...');
      await _controller!.pause();
      isPlaying.value = false;
    } else {
      Methods.printLog('Playing video...');
      await _controller!.play();
      isPlaying.value = true;
    }

    //  isPlaying.notifyListeners();
  }

  Widget _buildCloseButton() {
    return Positioned(
      top: 10,
      right: 20,
      child: IconButton(
        icon: const Icon(Icons.close, color: Colors.white, size: 30),
        onPressed: () {
          _controller?.pause();
          _controller?.seekTo(Duration.zero);
          Navigator.pop(context);
        },
      ),
    );
  }

  Widget _buildPlayButton() {
    return Center(
      child: GestureDetector(
        onTap: _toggleVideoPlayback,
        child: ValueListenableBuilder<bool>(
          valueListenable: isPlaying,
          builder: (context, isPlaying, child) {
            return isPlaying
                ? const SizedBox()
                : const Icon(Icons.play_arrow, size: 80, color: Colors.white);
          },
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // videoDuration = Duration.zero;
    isPlaying = ValueNotifier<bool>(true);
    videoSeeker = ValueNotifier<double>(0.0);
    _initializeController();
  }

  @override
  void dispose() {
    _controller?.dispose();
    // videoDuration=Duration.zero;
    isPlaying.dispose();
    videoSeeker.dispose();

    super.dispose();
  }

  Future<void> _initializeController() async {
    await _controller?.dispose();
    _controller = null;

    _controller = widget.entity.albums?.file != ''
        ? VideoPlayerController.networkUrl(
            Uri.parse(EndPoints.getImage(widget.entity.albums!.file!)),
          )
        : VideoPlayerController.file(widget.entity.albums!.videoFile!);

    await _controller!.initialize();

    _controller!.addListener(() {
      if (_controller!.value.isPlaying) {
        videoSeeker.value = _controller!.value.position.inSeconds.toDouble();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isMe = Methods.isMe('${widget.entity.userId}');
    final double videoWidth = ScreenUtil().screenWidth * 0.6;
    final double videoHeight = ScreenUtil().screenHeight * 0.4;

    return GestureDetector(
      onTap: _openFullScreenVideo,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) _buildVideoContainer(videoWidth, videoHeight, isMe),
          10.wBox,
          if (isMe) _buildVideoContainer(videoWidth, videoHeight, isMe),
        ],
      ),
    );
  }

  Widget _buildVideoContainer(double width, double height, bool isMe) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: ColorManager.black12,
      ),
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          _buildVideoThumbnail(width, height, isMe),
          _buildProgressIndicator(),
          Align(
            alignment: Alignment.bottomRight,
            child: Container(
              padding: context.paddingSymmetric(horizontal: 5),
              height: height * 0.1,
              decoration: BoxDecoration(
                color: ColorManager.black.withValues(alpha: (0.2)),
                borderRadius: 10.radius,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if ((widget.entity.albums?.duration ?? '') != '')
                    SizedBox(
                      height: height * 0.1,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.video_camera_back,
                            color: ColorManager.white,
                          ),
                          TextWidget(
                            Methods().formatDuration(
                                widget.entity.albums?.duration ?? ''),
                            style: context.bodyMedium.w400.colorExt(
                              ColorManager.whiteColor.withValues(alpha: (0.8)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  _SeenWidget(entity: widget.entity),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoThumbnail(double width, double height, bool isMe) {
    return widget.entity.albums?.firstFrameFile != null
        ? Image.file(
            widget.entity.albums!.firstFrameFile!,
            width: width,
            height: height,
            fit: BoxFit.cover,
          )
        : ImageViewWidget(
            url: EndPoints.getImage(widget.entity.albums?.firstFrame ?? ''),
            width: width,
            height: height,
          );
  }

  Widget _buildProgressIndicator() {
    return ValueListenableBuilder<Map<int, double>>(
      valueListenable: videoProgressNotifier,
      builder: (context, value, child) {
        Methods.printLog(
            'progressNotifier.progressNotifier ${videoProgressNotifier.value}');

        final progress = (value[widget.entity.id] ?? 0);
        final currentKey =
            widget.params.userId.toString() + widget.entity.id.toString();
        final currentValue = MessageVideoWidgetState.currentTime[currentKey];
        final messageId = widget.entity.id;

        Methods.printLog("🎥 Check current upload progress --- $progress");
        Methods.printLog(
            "Key: $currentKey | Value: $currentValue | MessageID: $messageId");
//why when 🎥 Check current upload progress --- 0.0 the indicator appears
        if ((progress > 0 && progress < 1.0) ) {
          return CircularProgressIndicator(
            value: progress,
            backgroundColor: ColorManager.gray,
            color: ColorManager.primary,
            strokeWidth: 6.0,
          );
        } else {
          return const Icon(Icons.play_arrow,
              color: ColorManager.white, size: 30);
        }
      },
    );
  }
}
