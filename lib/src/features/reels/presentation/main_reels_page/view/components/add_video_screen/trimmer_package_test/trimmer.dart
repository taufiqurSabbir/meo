// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/view/components/add_video_screen/trimmer_package_test/storage_dir.dart';
import 'package:video_player/video_player.dart';

import 'file_formats.dart';


enum TrimmerEvent { initialized }

/// Helps in loading video from file, saving trimmed video to a file
/// and gives video playback controls. Some of the helpful methods
/// are:
/// * [loadVideo()]
/// * [saveTrimmedVideo()]
/// * [videoPlaybackControl()]
class Trimmer {
  // final FlutterFFmpeg _flutterFFmpeg = FFmpegKit();

  final StreamController<TrimmerEvent> _controller =
      StreamController<TrimmerEvent>.broadcast();

  VideoPlayerController? _videoPlayerController;

  VideoPlayerController? get videoPlayerController => _videoPlayerController;

  File? currentVideoFile;

  /// Listen to this stream to catch the events
  Stream<TrimmerEvent> get eventStream => _controller.stream;

  /// Loads a video using the path provided.
  ///
  /// Returns the loaded video file.
  Future<void> loadVideo({required File videoFile}) async {
    currentVideoFile = videoFile;
    if (videoFile.existsSync()) {
      _videoPlayerController = VideoPlayerController.file(currentVideoFile!);
      await _videoPlayerController!.initialize().then((_) {
        _controller.add(TrimmerEvent.initialized);
      });
    }
  }

  // Future<String> _createFolderInAppDocDir(
  //     String folderName,
  //     StorageDir? storageDir,
  //     File videoFile, // Add the video file to be saved
  //     ) async {
  //   Directory? directory;
  //
  //   // Determine which directory to use based on the `storageDir` argument
  //   if (storageDir == null) {
  //     directory = await getApplicationDocumentsDirectory();
  //     log('Using applicationDocumentsDirectory: ${directory.path}');
  //   } else {
  //     switch (storageDir) {
  //       case StorageDir.temporaryDirectory:
  //         directory = await getTemporaryDirectory();
  //         break;
  //       case StorageDir.applicationDocumentsDirectory:
  //         directory = await getApplicationDocumentsDirectory();
  //         break;
  //       case StorageDir.externalStorageDirectory:
  //         directory = await getExternalStorageDirectory();
  //         break;
  //     }
  //   }
  //
  //   if (directory == null) {
  //     throw Exception('Unable to retrieve the directory.');
  //   }
  //
  //   // Directory + folder name
  //   final Directory directoryFolder = Directory('${directory.path}/$folderName');
  //
  //   if (await directoryFolder.exists()) {
  //     // If folder already exists, return the path
  //     log('Folder already exists: ${directoryFolder.path}');
  //   } else {
  //     // If folder doesn't exist, create it
  //     log('Creating folder: ${directoryFolder.path}');
  //     try {
  //       await directoryFolder.create(recursive: true);
  //     } catch (e) {
  //       log('Error creating folder: $e');
  //       rethrow; // Rethrow the error to be handled by the caller
  //     }
  //   }
  //
  //   // Now that the folder exists, let's save the video in that folder
  //   try {
  //     // Generate a new path for the video to save in the folder
  //     final String videoPath = '${directoryFolder.path}/${videoFile.uri.pathSegments.last}';
  //     final File savedVideoFile = await videoFile.copy(videoPath);
  //
  //     // Check if the video file was saved successfully
  //     if (await savedVideoFile.exists()) {
  //       log('Video saved successfully jak jak : ${savedVideoFile.path}');
  //       return savedVideoFile.path; // Return the path of the saved video
  //     } else {
  //       log('Failed to save the video.');
  //       throw Exception('Failed to save the video.');
  //     }
  //   } catch (e) {
  //     log('Error saving the video: $e');
  //     rethrow; // Rethrow the error to be handled by the caller
  //   }
  // }

  /// Saves the trimmed video to file system.
  ///
  ///
  /// The required parameters are [startValue], [endValue] & [onSave].
  ///
  /// The optional parameters are [videoFolderName], [videoFileName],
  /// [outputFormat], [fpsGIF], [scaleGIF], [applyVideoEncoding].
  ///
  /// The `@required` parameter [startValue] is for providing a starting point
  /// to the trimmed video. To be specified in `milliseconds`.
  ///
  /// The `@required` parameter [endValue] is for providing an ending point
  /// to the trimmed video. To be specified in `milliseconds`.
  ///
  /// The `@required` parameter [onSave] is a callback Function that helps to
  /// retrieve the output path as the FFmpeg processing is complete. Returns a
  /// `String`.
  ///
  /// The parameter [videoFolderName] is used to
  /// pass a folder name which will be used for creating a new
  /// folder in the selected directory. The default value for
  /// it is `Trimmer`.
  ///
  /// The parameter [videoFileName] is used for giving
  /// a new name to the trimmed video file. By default the
  /// trimmed video is named as `<original_file_name>_trimmed.mp4`.
  ///
  /// The parameter [outputFormat] is used for providing a
  /// file format to the trimmed video. This only accepts value
  /// of [FileFormat] type. By default it is set to `FileFormat.mp4`,
  /// which is for `mp4` files.
  ///
  /// The parameter [storageDir] can be used for providing a storage
  /// location option. It accepts only [StorageDir] values. By default
  /// it is set to [applicationDocumentsDirectory]. Some of the
  /// storage types are:
  ///
  /// * [temporaryDirectory] (Only accessible from inside the app, can be
  /// cleared at anytime)
  ///
  /// * [applicationDocumentsDirectory] (Only accessible from inside the app)
  ///
  /// * [externalStorageDirectory] (Supports only `Android`, accessible externally)
  ///
  /// The parameters [fpsGIF] & [scaleGIF] are used only if the
  /// selected output format is `FileFormat.gif`.
  ///
  /// * [fpsGIF] for providing a FPS value (by default it is set
  /// to `10`)
  ///
  ///
  /// * [scaleGIF] for proving a width to output GIF, the height
  /// is selected by maintaining the aspect ratio automatically (by
  /// default it is set to `480`)
  ///
  ///
  /// * [applyVideoEncoding] for specifying whether to apply video
  /// encoding (by default it is set to `false`).
  ///
  ///
  /// ADVANCED OPTION:
  ///
  /// If you want to give custom `FFmpeg` command, then define
  /// [ffmpegCommand] & [customVideoFormat] strings. The `input path`,
  /// `output path`, `start` and `end` position is already define.
  ///
  /// NOTE: The advanced option does not provide any safety check, so if wrong
  /// video format is passed in [customVideoFormat], then the app may
  /// crash.

  Future<void> saveTrimmedVideo({
    required double startValue,
    required double endValue,
    required Function(String? outputPath) onSave,
    bool applyVideoEncoding = false,
    FileFormat? outputFormat,
    String? ffmpegCommand,
    String? customVideoFormat,
    int? fpsGIF,
    int? scaleGIF,
    String? videoFolderName,
    String? videoFileName,
    StorageDir? storageDir,
  }) async {
    final String videoPath = currentVideoFile!.path;
    final String videoName = path.basenameWithoutExtension(videoPath);

    // Formatting Date and Time
    String formattedDateTime = DateTime.now().toIso8601String().replaceAll(':', '-');

    videoFolderName ??= "Trimmer";
    videoFileName ??= "${videoName}_trimmed_$formattedDateTime";

    // Replace spaces in the filename for compatibility
    videoFileName = videoFileName.replaceAll(' ', '_');

    // Create output folder
    final String outputFolder = await _createFolderInAppDocDir(
      videoFolderName,
      storageDir ?? StorageDir.applicationDocumentsDirectory,
      currentVideoFile!,
    );

    // Set output format and file extension
    outputFormat ??= FileFormat.mp4;
    String fileExtension = outputFormat == FileFormat.gif ? 'gif' : 'mp4';
    if (customVideoFormat != null) {
      fileExtension = customVideoFormat;
    }

    final String outputPath = path.join(outputFolder, "$videoFileName.$fileExtension");

    // Format start and end times
    String startTime = _formatDuration(Duration(milliseconds: startValue.toInt()));
    String duration = _formatDuration(
      Duration(milliseconds: (endValue - startValue).toInt()),
    );

    log("Start Time: $startTime, Duration: $duration");
    log("Output Path: $outputPath");

    // Build FFmpeg command
    String trimCommand = '-ss $startTime -i "$videoPath" -t $duration -avoid_negative_ts make_zero ';
    String command;

    if (ffmpegCommand == null) {
      command = '$trimCommand-c:a copy ';
      if (!applyVideoEncoding) {
        command += '-c:v copy ';
      }
      if (outputFormat == FileFormat.gif) {
        fpsGIF ??= 10;
        scaleGIF ??= 480;
        command = '$trimCommand -vf "fps=$fpsGIF,scale=$scaleGIF:-1:flags=lanczos,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse" -loop 0 ';
      }
    } else {
      command = trimCommand + ffmpegCommand;
    }

    command += '"$outputPath"';

    log("Executing FFmpeg Command: $command");

    // Execute FFmpeg command
    FFmpegKit.executeAsync(command, (session) async {
    //  final String state = FFmpegKitConfig.sessionStateToString(await session.getState());
      final ReturnCode? returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        log("FFmpeg process completed successfully.");
        onSave(outputPath);
      } else {
        log("FFmpeg process failed with return code $returnCode");
        onSave(null);
      }
    });
  }

  /// Formats a Duration to FFmpeg-compatible time (hh:mm:ss.SSS)
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitsMilliseconds(int n) => n.toString().padLeft(3, '0');

    final String hours = twoDigits(duration.inHours);
    final String minutes = twoDigits(duration.inMinutes.remainder(60));
    final String seconds = twoDigits(duration.inSeconds.remainder(60));
    final String milliseconds = twoDigitsMilliseconds(duration.inMilliseconds.remainder(1000));

    return "$hours:$minutes:$seconds.$milliseconds";
  }

  /// Creates a folder in the application's document directory
  Future<String> _createFolderInAppDocDir(
      String folderName,
      StorageDir storageDir,
      File videoFile,
      ) async {
    final directory = await getApplicationDocumentsDirectory();
    final String folderPath = path.join(directory.path, folderName);

    final Directory folder = Directory(folderPath);
    if (!folder.existsSync()) {
      await folder.create(recursive: true);
    }
    return folder.path;
  }




  /// For getting the video controller state, to know whether the
  /// video is playing or paused currently.
  ///
  /// The two required parameters are [startValue] & [endValue]
  ///
  /// * [startValue] is the current starting point of the video.
  /// * [endValue] is the current ending point of the video.
  ///
  /// Returns a `Future<bool>`, if `true` then video is playing
  /// otherwise paused.
  Future<bool> videoPlaybackControl({
    required double startValue,
    required double endValue,
  }) async {
    if (videoPlayerController!.value.isPlaying) {
      await videoPlayerController!.pause();
      return false;
    } else {
      if (videoPlayerController!.value.position.inMilliseconds >=
          endValue.toInt()) {
        await videoPlayerController!
            .seekTo(Duration(milliseconds: startValue.toInt()));
        await videoPlayerController!.play();
        return true;
      } else {
        await videoPlayerController!.play();
        return true;
      }
    }
  }

  /// Clean up
  void dispose() {
    _controller.close();
  }
}
