import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:general/src/core/index.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class AlphaAssetCacheManager {
  static final AlphaAssetCacheManager _instance =
      AlphaAssetCacheManager._internal();
  factory AlphaAssetCacheManager() => _instance;
  AlphaAssetCacheManager._internal() {
    _init();
  }

  final Dio _dio = Dio();
  static const String _hiveBoxName = 'alpha_cache_box';
  Box<String>? _cacheBox;

  Future<void> _init() async {
    await initHive();
  }

  Future<void> initHive() async {
    if (!Hive.isBoxOpen(_hiveBoxName)) {
      Hive.init(EndPoints.localPath);
      _cacheBox = await Hive.openBox<String>(_hiveBoxName);
    } else {
      _cacheBox = Hive.box<String>(_hiveBoxName);
    }
  }

  String extractRelativePath(String url) {
    String prefix = EndPoints.storageURL;
    final index = url.indexOf(prefix);
    if (index != -1) {
      return url.substring(index + prefix.length);
    }
    return url;
  }

  String getCachePath() {
    return EndPoints.localPath;
  }

  Future<void> _saveCachedAsset(String url, String path) async {
    final cleanKey = extractRelativePath(url);
    await _cacheBox?.put(cleanKey, path);
  }

  Future<File?> _downloadAndCacheAsset(
    String url, {
    Function(int, int)? onReceiveProgress,
  }) async {
    final appPath = getCachePath();
    final cleanKey = extractRelativePath(url);
    final file = File('$appPath/$cleanKey');

    try {
      await file.parent.create(recursive: true);
      final response = await _dio.get(
        url,
        onReceiveProgress: onReceiveProgress,
        options: Options(responseType: ResponseType.bytes),
      );
      await file.writeAsBytes(response.data);
      await _saveCachedAsset(url, file.path);
      return file;
    } catch (e) {
      Methods.printLog('Download failed for $url: $e');
      return null;
    }
  }

  Future<File?> downloadWithProgress(
    String url, {
    Function(int, int)? onReceiveProgress,
  }) async {
    // final appPath = getCachePath();
    // final cleanKey = extractRelativePath(url);
    // final file = File('$appPath/$cleanKey');

    try {
      // await file.parent.create(recursive: true);
      // final response = await _dio.get(
      // url,
      // onReceiveProgress: onReceiveProgress,
      // options: Options(responseType: ResponseType.bytes),
      // );
      // await file.writeAsBytes(response.data);
      final file = await getProcessedVideoFile(
        url,
        onReceiveProgress: onReceiveProgress,
      );
      return file;
    } catch (e) {
      Methods.printLog('Download failed for $url: $e');
      return null;
    }
  }

  Future<File?> getCachedAsset(
    String url, {
    Function(int, int)? onReceiveProgress,
  }) async {
    final uri_ = url.contains('https') ? url : EndPoints.getImage(url);
    final appPath = getCachePath();
    final cleanKey = extractRelativePath(uri_);
    final file = File('$appPath/$cleanKey');

    if (await file.exists()) {
      return file;
    } else {
      return await _downloadAndCacheAsset(
        uri_,
        onReceiveProgress: onReceiveProgress,
      );
    }
  }

  Future<File?> isExistFile(String url) async {
    final uri_ = url.contains('https') ? url : EndPoints.getImage(url);
    final appPath = getCachePath();
    final cleanKey = extractRelativePath(uri_);
    final file = File('$appPath/$cleanKey');
    return await file.exists() ? file : null;
  }

  Future<Uint8List?> getCachedAssetAsBytes(String url) async {
    final file = await getCachedAsset(url);
    return await file?.readAsBytes();
  }

  Future<File?> getProcessedVideoFile(
    String url, {
    Function(int, int)? onReceiveProgress,
  }) async {
    await initHive();

    final cleanKey = extractRelativePath(url);
    final processedKey = '${cleanKey}_processed';
    const total = 100;

    void report(int v) => onReceiveProgress?.call(v.clamp(0, total), total);

    // Phase boundaries
    const downloadEnd = 40;
    const analyzeEnd = 60;

    final cachedPath = _cacheBox?.get(processedKey);
    if (cachedPath != null) {
      final cachedFile = File(cachedPath);
      if (await cachedFile.exists()) {
        report(total);
        return cachedFile;
      } else {
        await _cacheBox?.delete(processedKey);
      }
    }

    // -------------------
    // 1) DOWNLOAD PROGRESS
    // -------------------
    final originalFile = await getCachedAsset(
      url,
      onReceiveProgress: (received, totalBytes) {
        if (totalBytes > 0) {
          final p = ((received / totalBytes) * downloadEnd).toInt();
          report(p);
        }
      },
    );

    if (originalFile == null || !await originalFile.exists()) {
      Methods.printLog('Download failed: $url');
      return null;
    }

    report(downloadEnd);

    // -------------------
    // 2) ANALYZE PHASE
    // -------------------
    String result;
    try {
      result = await ColorAnalyzer().detectColoredHalfFast(originalFile.path);
    } catch (e) {
      Methods.printLog('Analyze error: $e');
      return null;
    }

    report(analyzeEnd);

    final processedPath = '${getCachePath()}/${cleanKey}_processed.mp4';
    final processedFile = File(processedPath);

    String cmd = '';
    if (result == "left") {
      cmd = '-i "${originalFile.path}" '
          '-filter_complex "[0:v]crop=iw/2:ih:0:0[left];'
          '[0:v]crop=iw/2:ih:iw/2:0[right];'
          '[right][left]hstack=inputs=2[v]" '
          '-map "[v]" -map 0:a? -c:a copy '
          '-c:v libx264 -preset ultrafast -crf 18 '
          '"$processedPath"';
    } else if (result == "right") {
      cmd = '-i "${originalFile.path}" '
          '-filter_complex "[0:v]crop=iw/2:ih:iw/2:0[right];'
          '[0:v]crop=iw/2:ih:0:0[left];'
          '[left][right]hstack=inputs=2[v]" '
          '-map "[v]" -map 0:a? -c:a copy '
          '-c:v libx264 -preset ultrafast -crf 18 '
          '"$processedPath"';
    } else {
      return null;
    }

    // TRY TO GET DURATION (safer progress)
    double? durationSec;
    try {
      final infoSession =
          await FFprobeKit.getMediaInformation(originalFile.path);
      final info = infoSession.getMediaInformation();
      final durStr = info?.getDuration();
      durationSec = double.tryParse(durStr ?? "");
    } catch (_) {}

    // -------------------
    // 3) FFmpeg WITH PROGRESS
    // -------------------
    final ffmpegCompleter = Completer<void>();
    const ffmpegStart = analyzeEnd;
    const ffmpegEnd = total;

    await FFmpegKit.executeAsync(
      cmd,
      (session) async {
        final rc = await session.getReturnCode();
        if (rc == null || !rc.isValueSuccess()) {
          ffmpegCompleter.complete();
          return;
        }
        ffmpegCompleter.complete();
      },
      (_) {},
      (stats) {
        final timeMs = stats.getTime();
        if (timeMs > 0) {
          final currentSec = timeMs / 1000.0;
          double frac;

          if (durationSec != null && durationSec > 0) {
            frac = (currentSec / durationSec).clamp(0.0, 1.0);
          } else {
            // fallback – assume 60s max
            frac = (currentSec / 60.0).clamp(0.0, 1.0);
          }

          final p = ffmpegStart + ((ffmpegEnd - ffmpegStart) * frac).toInt();
          report(p);
        }
      },
    );

    await ffmpegCompleter.future;

    if (await processedFile.exists()) {
      await _cacheBox?.put(processedKey, processedPath);
      report(total);
      return processedFile;
    }

    return null;
  }
}

class ColorAnalyzer {
  static final ColorAnalyzer _instance = ColorAnalyzer._internal();
  factory ColorAnalyzer() => _instance;
  ColorAnalyzer._internal();

  double _rgbToHue(double r, double g, double b) {
    final rf = r / 255.0;
    final gf = g / 255.0;
    final bf = b / 255.0;

    final maxVal = max(rf, max(gf, bf));
    final minVal = min(rf, min(gf, bf));
    final delta = maxVal - minVal;

    if (delta == 0) return 0.0;

    double hue;
    if (maxVal == rf) {
      hue = ((gf - bf) / delta) % 6;
    } else if (maxVal == gf) {
      hue = ((bf - rf) / delta) + 2;
    } else {
      hue = ((rf - gf) / delta) + 4;
    }

    hue *= 60;
    if (hue < 0) hue += 360;
    return hue;
  }

  double _rgbToSaturation(double r, double g, double b) {
    final rf = r / 255.0;
    final gf = g / 255.0;
    final bf = b / 255.0;

    final maxVal = max(rf, max(gf, bf));
    final minVal = min(rf, min(gf, bf));

    if (maxVal == 0) return 0.0;
    return (maxVal - minVal) / maxVal;
  }

  double _rgbToBrightness(double r, double g, double b) {
    final rf = r / 255.0;
    final gf = g / 255.0;
    final bf = b / 255.0;
    return max(rf, max(gf, bf));
  }

  double _colorDiversityFromDecoded(img.Image decoded) {
    final image =
        (decoded.width > 400) ? img.copyResize(decoded, width: 400) : decoded;
    final cropH = (image.height * 0.75).floor();
    final cropped = img.copyCrop(image,
        x: 0, y: 0, width: image.width, height: max(1, cropH));

    final hueBuckets = <int>{};
    int totalColoredPixels = 0;
    double totalSaturation = 0.0;
    double totalBrightness = 0.0;

    for (int y = 0; y < cropped.height; y++) {
      for (int x = 0; x < cropped.width; x++) {
        final pixel = cropped.getPixel(x, y);
        final r = pixel.r.toDouble();
        final g = pixel.g.toDouble();
        final b = pixel.b.toDouble();

        final sat = _rgbToSaturation(r, g, b);
        final brightness = _rgbToBrightness(r, g, b);

        if (sat < 0.15 && brightness > 0.9) continue;
        if (sat < 0.1) continue;
        if (brightness < 0.05) continue;

        final hue = _rgbToHue(r, g, b);
        final hueBucket = (hue / 15).floor();
        hueBuckets.add(hueBucket);

        totalColoredPixels++;
        totalSaturation += sat;
        totalBrightness += brightness;
      }
    }

    if (totalColoredPixels == 0) return 0.0;

    final averageSaturation = totalSaturation / totalColoredPixels;
    final averageBrightness = totalBrightness / totalColoredPixels;
    final hueVariety = hueBuckets.length / 24.0;

    final diversity = (hueVariety * 0.45) +
        (averageSaturation * 0.5) +
        (averageBrightness * 0.05);

    if (averageSaturation < 0.15) {
      return diversity * 0.5;
    }

    return min(1.0, diversity);
  }

  Future<double> _getVideoDuration(String videoPath) async {
    final session = await FFprobeKit.getMediaInformation(videoPath);
    final info = session.getMediaInformation();
    if (info != null) {
      final durationStr = info.getDuration();
      if (durationStr != null) {
        return double.tryParse(durationStr) ?? 0.0;
      }
    }
    return 0.0;
  }

  Future<String> detectColoredHalfFast(String videoPath) async {
    final tempDir = await getTemporaryDirectory();

    final duration = await _getVideoDuration(videoPath);
    final minEdge = (duration <= 5.0) ? 0.01 : 0.5;

    final times = (duration <= 5.0)
        ? List.generate(3, (i) {
            final step = duration / 4;
            return ((i + 1) * step).clamp(minEdge, duration - minEdge);
          })
        : [
            (duration * 0.25).clamp(minEdge, duration - minEdge),
            (duration * 0.5).clamp(minEdge, duration - minEdge),
            (duration * 0.75).clamp(minEdge, duration - minEdge),
          ];

    double leftSum = 0.0;
    double rightSum = 0.0;

    for (final t in times) {
      final thumbPath = '${tempDir.path}/frame_${t.toStringAsFixed(2)}.jpg';
      final cmd =
          '-ss $t -i "$videoPath" -vframes 1 -q:v 1 -vf scale=320:-2 "$thumbPath"';
      await FFmpegKit.execute(cmd);

      final thumbFile = File(thumbPath);
      if (await thumbFile.exists()) {
        final bytes = await thumbFile.readAsBytes();
        final decoded = img.decodeImage(bytes);
        await thumbFile.delete();

        if (decoded == null) continue;

        final halfW = decoded.width ~/ 2;
        final leftImg = img.copyCrop(decoded,
            x: 0, y: 0, width: halfW, height: decoded.height);
        final rightImg = img.copyCrop(decoded,
            x: halfW,
            y: 0,
            width: decoded.width - halfW,
            height: decoded.height);

        Methods.printLog(
            'Frame at $t: Left width=${leftImg.width}, Right width=${rightImg.width}, Total width=${decoded.width}');

        leftSum += _colorDiversityFromDecoded(leftImg);
        rightSum += _colorDiversityFromDecoded(rightImg);
      }
    }

    Methods.printLog('Left Sum: $leftSum, Right Sum: $rightSum');

    final result = leftSum > rightSum ? "left" : "right";
    Methods.printLog('Selected half: $result');
    return result;
  }
}

/// Helper singleton to get device available memory info (in MB)
// class DeviceMemoryInfo {
//   static final DeviceMemoryInfo _instance = DeviceMemoryInfo._internal();
//   static const MethodChannel _channel = MethodChannel('device_memory_channel');
//   int? _totalAvailableMemoryInMB;

//   factory DeviceMemoryInfo() => _instance;

//   DeviceMemoryInfo._internal();

//   /// Initialize the memory info by calling native platform
//   Future<void> init() async {
//     try {
//       final int memoryInMB = await _channel.invokeMethod('getAvailableMemory');
//       _totalAvailableMemoryInMB = memoryInMB;
//     } catch (_) {}
//   }

//   int? get totalAvailableMemoryInMB => _totalAvailableMemoryInMB;
// }
