import 'dart:io';
import 'dart:ui' as ui;

import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/messages/presentation/messages/blocs/fetch_messages/fetch_messages_bloc.dart';
import 'package:general/src/features/messages/presentation/messages/blocs/send_message/send_messages_bloc.dart';
import 'package:general/src/features/messages/presentation/messages/blocs/toggle_app_bar/toggle_app_bar_bloc.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/view/components/add_video_screen/trimmer_package_test/trim_viewer.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/view/components/add_video_screen/trimmer_package_test/trimmer.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/view/components/add_video_screen/trimmer_package_test/video_viewer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_compress/video_compress.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import '../../../../../../../messages/domain/entities/messages_entity.dart';
import '../../../../../../../messages/presentation/messages/view/messages_page.dart';

class EditVideo extends StatefulWidget {
  final SendVideoParam sendVideoMessageParam;

  const EditVideo({
    super.key,
    required this.sendVideoMessageParam,
  });

  @override
  EditVideoState createState() => EditVideoState();
}

class EditVideoState extends State<EditVideo> {
  String video = "";
  String subscribtion = "";

  final Trimmer _trimmer = Trimmer();
  late TextEditingController subTitleController;

  final ValueNotifier<double> startValueNotifier = ValueNotifier(0.0);
  final ValueNotifier<double> endValueNotifier = ValueNotifier(0.0);

  final ValueNotifier<bool> isPlayingNotifier = ValueNotifier(false);
  final ValueNotifier<bool> isUploadingNotifier = ValueNotifier(false);

  bool continueTrimming = false;

  Future<File?> compressVideo(File inputFile) async {
    final stopwatch = Stopwatch()..start();

    VideoCompress.setLogLevel(0);
    final subscription = VideoCompress.compressProgress$.subscribe((progress) {
      MessageVideoWidgetState.videoProgressNotifier.notifyListeners();
    });

    int originalSize = await inputFile.length();
    Methods.printLog(
        'Original File Size: ${(originalSize / (1024 * 1024)).toStringAsFixed(2)} MB');

    MediaInfo? mediaInfo = await VideoCompress.compressVideo(
      inputFile.path,
      quality: VideoQuality.LowQuality,
      frameRate: 15,
      includeAudio: true,
      deleteOrigin: false,
    );

    subscription.unsubscribe();
    stopwatch.stop();

    if (mediaInfo?.file != null) {
      File compressedFile = File(mediaInfo!.file!.path);
      int compressedSize = await compressedFile.length();
      Methods.printLog(
          'Compressed File Size: ${(compressedSize / (1024 * 1024)).toStringAsFixed(2)} MB');

      double reductionPercentage =
          ((originalSize - compressedSize) / originalSize) * 100;
      Methods.printLog(
          'Reduced Size by: ${reductionPercentage.toStringAsFixed(2)}%');
      Methods.printLog('Compression Time: ${stopwatch.elapsed.inSeconds}s');

      return compressedFile;
    }
    Methods.printLog('Compression Failed');
    return null;
  }

  Future<String?> _saveVideo(BuildContext context) async {
    Methods.printLog("Starting video save...");
    String? savedPath;
    Duration? duration = Duration.zero;
    continueTrimming = false;

    isUploadingNotifier.value = true;

    await _trimmer.saveTrimmedVideo(
      startValue: startValueNotifier.value,
      endValue: endValueNotifier.value,
      onSave: (outputPath) async {
        Methods.printLog("onSave callback triggered: $outputPath");
        if (outputPath == null) return;

        duration = await getVideoDuration(outputPath);
        if (duration != null && (duration?.inSeconds ?? 0) > 120) {
          Methods.showToast(context,
              isError: true, message: StringManager.largeVideo.tr());
        } else {
          savedPath = outputPath;
          video = outputPath;
          continueTrimming = true;
          Methods.printLog("Video trimming successful: $video");
        }
      },
    );

    await Future.delayed(const Duration(seconds: 1));

    if (widget.sendVideoMessageParam.isReels == true) {
      Future.delayed(const Duration(seconds: 3), () async {
        di<UploadReelBloc>().add(
          GetPreSignedUrlEvent(
            UploadReelParam(
              reel: File(video),
              description: subscribtion,
            ),
          ),
        );
        isUploadingNotifier.value = false;
        Navigator.pop(context);
      });
    }
    else {
      try {
        Methods.printLog("onSaveVideo [Step 1] Start saving video");

        String formattedTime = DateFormat('hh:mm:ss a').format(DateTime.now());
        int currentT = DateTime.now().millisecondsSinceEpoch;
        String videoId =
            (widget.sendVideoMessageParam.userId ?? '') + currentT.toString();

        Methods.printLog("onSaveVideo [Step 2] Time: $formattedTime | currentT: $currentT | videoId: $videoId");

        if (video.isEmpty || !(await File(video).exists())) {
          Methods.printLog("onSaveVideo [Step 3] Video path invalid or file not found: $video");
          return '';
        }
        Methods.printLog("onSaveVideo [Step 4] Video file exists: ${File(video).path}");

        File? firstFrame = await getFirstFrameAsFile(File(video));
        Methods.printLog("onSaveVideo [Step 5] First frame generated: ${firstFrame?.path ?? 'null'}");

        final messagesEntity = MessagesEntity(
          id: currentT,
          userId: MyDataModel.getInstance().id,
          status: 'sended',
          type: 'video',
          createdAt: formattedTime,
          messageState: MessageState.sending,
          albums: AlbumsEntity(
            isLocal: true,
            videoFile: File(video),
            firstFrameFile: firstFrame,
            duration:
            Methods().formatDuration((duration ?? Duration.zero).toString()),
          ),
        );
        Methods.printLog("onSaveVideo [Step 6] Message entity created with ID: ${messagesEntity.id}");

        di<ToggleAppBarBloc>().add(const InitAppBarEvent());
        Methods.printLog("onSaveVideo [Step 7] ToggleAppBarBloc initialized");

        di<FetchMessagesBloc>().add(
          AddMessageLocalEvent(
            message: messagesEntity,
            isUploadingVideo: true,
            userId: widget.sendVideoMessageParam.userId,
          ),
        );
        Methods.printLog("onSaveVideo [Step 8] Message added locally (userId: ${widget.sendVideoMessageParam.userId})");

        Navigator.pop(context);
        Methods.printLog("onSaveVideo [Step 9] Navigator.pop executed");

        Future.microtask(() {
          Methods.printLog("onSaveVideo [Step 10] Microtask started for video upload");

          final key = MessageVideoWidgetState.currentTime[videoId] ?? currentT;
          MessageVideoWidgetState.videoProgressNotifier.value[key] = 0.01;
          Methods.printLog("onSaveVideo [Step 11] Progress initialized for key: $key");

          MessageVideoWidgetState.currentTime[
          widget.sendVideoMessageParam.userId.toString() +
              currentT.toString()] = currentT;
          Methods.printLog("onSaveVideo [Step 12] currentTime map updated with messageId: $currentT");

          di<SendMessagesBloc>().add(
            SendVideoMessagesEvent(
              xFile: File(video),
              duration: duration.toString(),
              userId: widget.sendVideoMessageParam.userId ?? '',
              videoId: videoId,
            ),
          );
          Methods.printLog("onSaveVideo [Step 13] SendVideoMessagesEvent dispatched");
        });
      } catch (e, s) {
        Methods.printLog("onSaveVideo [Error] Unexpected error: $e\n$s");
      }
    }

    isUploadingNotifier.value = false;
    return savedPath;
  }

  Future<File?> getFirstFrameAsFile(File videoFile) async {
    if (videoFile.path.isEmpty || !(await videoFile.exists())) {
      print('⚠️ Invalid video file path: ${videoFile.path}');
      return null;
    }

    final tempDir = await getTemporaryDirectory();
    final filePath = await VideoThumbnail.thumbnailFile(
      video: videoFile.path,
      thumbnailPath: tempDir.path,
      imageFormat: ImageFormat.PNG,
      maxHeight: 200,
      quality: 75,
    );

    return filePath != null ? File(filePath) : null;
  }

  Future<Duration?> getVideoDuration(String videoPath) async {
    final controller = VideoPlayerController.file(File(videoPath));
    await controller.initialize();
    final duration = controller.value.duration;
    controller.dispose();
    return duration;
  }

  void _loadVideo() {
    _trimmer.loadVideo(videoFile: widget.sendVideoMessageParam.video!);
  }

  @override
  void initState() {
    super.initState();
    _loadVideo();
    subTitleController = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: ColorManager.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: ColorManager.black,
        body: SafeArea(
          top: true,
          bottom: false,
          left: false,
          right: false,
          child: Stack(
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                child: VideoViewer(trimmer: _trimmer),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: isPlayingNotifier,
                builder: (context, isPlaying, _) {
                  return InkWell(
                    onTap: () async {
                      bool playbackState = await _trimmer.videoPlaybackControl(
                        startValue: startValueNotifier.value,
                        endValue: endValueNotifier.value,
                      );
                      isPlayingNotifier.value = playbackState;
                    },
                    child: Center(
                      child: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 90.0.h,
                        color: ColorManager.offWhite.withValues(alpha: 0.6),
                      ),
                    ),
                  );
                },
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: context.paddingOnly(start: 25, top: 20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: (0.5)),
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white, size: 25),
                    ),
                  ),
                  10.hBox,
                  Container(
                    padding: context.paddingSymmetric(horizontal: 20),
                    child: Directionality(
                      textDirection: ui.TextDirection.ltr,
                      child: TrimViewer(
                        trimmer: _trimmer,
                        viewerHeight: 50.0,
                        viewerWidth: MediaQuery.of(context).size.width - 20,
                        maxVideoLength: const Duration(minutes: 3),
                        onChangeStart: (value) =>
                            startValueNotifier.value = value,
                        onChangeEnd: (value) => endValueNotifier.value = value,
                        onChangePlaybackState: (value) =>
                            isPlayingNotifier.value = value,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (widget.sendVideoMessageParam.isReels != true)
                    SizedBox(
                      width: ScreenUtil().screenWidth,
                      height: ScreenUtil().screenWidth * 0.175,
                      child: BlocBuilder<SendMessagesBloc, SendMessagesState>(
                        bloc: di<SendMessagesBloc>(),
                        builder: (context, state) {
                          return ValueListenableBuilder<bool>(
                            valueListenable: isUploadingNotifier,
                            builder: (context, isUploading, _) {
                              return InkWell(
                                onDoubleTap: () async {
                                  if (!isUploading) {
                                    subscribtion = subTitleController.text;
                                    await _saveVideo(context);
                                  }
                                },
                                child: ButtonWidget(
                                  isLoading: isUploading,
                                  onPressed: () async {
                                    if (!isUploading) {
                                      subscribtion = subTitleController.text;
                                      await _saveVideo(context);
                                    }
                                  },
                                  padding: context.paddingSymmetric(
                                      horizontal: 30, vertical: 10),
                                  width: 80.w,
                                  height: 40.h,
                                  title: StringManager.send.tr(),
                                  fontSize: 13,
                                  backgroundColor: ColorManager.primary,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  if (widget.sendVideoMessageParam.isReels == true)
                    SizedBox(
                      width: ScreenUtil().screenWidth,
                      height: ScreenUtil().screenWidth * 0.175,
                      child: Row(
                        children: [
                          10.wBox,
                          Expanded(
                            flex: 2,
                            child: TextInputWidget(
                              StringManager.addSomeData.tr(),
                              textColor: ColorManager.offWhite,
                              hintStyle: context.bodyMedium
                                  .colorExt(ColorManager.offWhite),
                              controller: subTitleController,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: 30.radius,
                                borderSide: const BorderSide(
                                    width: 1.5, color: ColorManager.grey2),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: 30.radius,
                                borderSide: const BorderSide(
                                    width: 1.5, color: ColorManager.grey2),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: 30.radius,
                                borderSide: const BorderSide(
                                    width: 1.5, color: ColorManager.redAccount),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: 30.radius,
                                borderSide: const BorderSide(
                                    width: 1.5, color: ColorManager.grey2),
                              ),
                            ),
                          ),
                          10.wBox,
                          Expanded(
                            child: ValueListenableBuilder<bool>(
                              valueListenable: isUploadingNotifier,
                              builder: (context, isUploading, _) {
                                return InkWell(
                                  onDoubleTap: isUploading
                                      ? () {}
                                      : () async {
                                          subscribtion =
                                              subTitleController.text;
                                          await _saveVideo(context);
                                        },
                                  child: ButtonWidget(
                                    isLoading: isUploading,
                                    onPressed: isUploading
                                        ? () {}
                                        : () async {
                                            subscribtion =
                                                subTitleController.text;
                                            await _saveVideo(context);
                                          },
                                    padding:
                                        context.paddingSymmetric(vertical: 10),
                                    height: 70.h,
                                    title: StringManager.send.tr(),
                                    backgroundColor: ColorManager.primary,
                                    fontSize: 13,
                                  ),
                                );
                              },
                            ),
                          ),
                          10.wBox,
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
