import 'dart:io';
import 'package:general/src/core/index.dart';

class SvgCacheManager {
  static final SvgCacheManager _instance = SvgCacheManager._internal();

  factory SvgCacheManager() => _instance;

  SvgCacheManager._internal() {
    _init();
  }

  final Dio _dio = Dio();
  static const String _hiveBoxName = 'svg_cache_box';
  Box? _cacheBox;

  Future _init() async {
    await initHive();
  }

  Future initHive() async {
    if (!Hive.isBoxOpen(_hiveBoxName)) {
      Hive.init(EndPoints.localPath);
      _cacheBox = await Hive.openBox(_hiveBoxName);
    } else {
      _cacheBox = Hive.box(_hiveBoxName);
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

  Future _saveCachedSvg(String url) async {
    final cleanKey = extractRelativePath(url);
    await _cacheBox?.put(cleanKey, cleanKey);
  }

  /// Downloads and caches an SVG file
  Future<File?> _downloadAndCacheSvg(String url) async {
    final appPath = getCachePath();
    final cleanKey = extractRelativePath(url);
    final file = File('$appPath/$cleanKey');

    try {
      await file.parent.create(recursive: true);
      final response = await _dio.get(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      await file.writeAsBytes(response.data);
      await _saveCachedSvg(url);
      return file;
    } catch (_) {
      return null;
    }
  }

  /// Downloads and caches an SVG file with progress
  Future<File?> downloadWithProgress(String url,
      {Function(int, int)? onReceiveProgress}) async {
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
      await _saveCachedSvg(url);
      return file;
    } catch (_) {
      return null;
    }
  }

  /// Returns a cached SVG file if available, otherwise downloads it
  Future<File?> getCachedSvg(String url) async {
    final String uri_ = url.contains('https') ? url : EndPoints.getImage(url);
    if (!uri_.endsWith('.svg')) return null; // Only handle SVGs

    final appPath = getCachePath();
    final cleanKey = extractRelativePath(uri_);
    final file = File('$appPath/$cleanKey');

    if (await file.exists()) {
      return file;
    } else {
      return await _downloadAndCacheSvg(uri_);
    }
  }

  /// Checks if the SVG file already exists locally
  Future<File?> isExistSvg(String url) async {
    final String uri_ = url.contains('https') ? url : EndPoints.getImage(url);
    if (!uri_.endsWith('.svg')) return null;

    final appPath = getCachePath();
    final cleanKey = extractRelativePath(uri_);
    final file = File('$appPath/$cleanKey');

    return await file.exists() ? file : null;
  }

  /// Returns the SVG file bytes (e.g., for rendering with flutter_svg)
  Future<List<int>?> getCachedSvgAsBytes(String url) async {
    final file = await getCachedSvg(url);
    return await file?.readAsBytes();
  }
}
