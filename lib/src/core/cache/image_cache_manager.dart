import 'dart:io';
// import 'package:path_provider/path_provider.dart';
import 'package:general/src/core/index.dart';

class AssetCacheManager {
  static final AssetCacheManager _instance = AssetCacheManager._internal();
  factory AssetCacheManager() => _instance;
  AssetCacheManager._internal() {
    _init();
  }
  final Dio _dio = Dio();
  static const String _hiveBoxName = 'asset_cache_box';
  Box<String>? _cacheBox;

  Future<void> _init() async {
    await initHive();
  }

  Future<void> initHive() async {
    if (!Hive.isBoxOpen(_hiveBoxName)) {
      // final directory = await getApplicationDocumentsDirectory();
      Hive.init(/* directory.path */ EndPoints.localPath);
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
    // final directory = await getApplicationDocumentsDirectory();
    return /* directory.path */ EndPoints.localPath;
  }

  Future<void> _saveCachedAsset(String url) async {
    final cleanKey = extractRelativePath(url);
    await _cacheBox?.put(cleanKey, cleanKey);
  }

  Future<File?> _downloadAndCacheAsset(String url) async {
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
      await _saveCachedAsset(url);
      return file;
    } catch (_) {
      return null;
    }
  }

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
      await _saveCachedAsset(url);
      return file;
    } catch (_) {
      return null;
    }
  }

  Future<File?> getCachedAsset(String url) async {
    final String uri_ = url.contains('https') ? url : EndPoints.getImage(url);
    final appPath = /* await */ getCachePath();
    final cleanKey = extractRelativePath(uri_);
    final file = File('$appPath/$cleanKey');

    if (await file.exists()) {
      return file;
    } else {
      return await _downloadAndCacheAsset(uri_);
    }
  }

  Future<File?> isExistFile(String url) async {
    final String uri_ = url.contains('https') ? url : EndPoints.getImage(url);
    final appPath = /* await */ getCachePath();
    final cleanKey = extractRelativePath(uri_);
    final file = File('$appPath/$cleanKey');
    return await file.exists() ? file : null;
  }

  Future<Uint8List?> getCachedAssetAsBytes(String url) async {
    final file = await getCachedAsset(url);
    return await file?.readAsBytes();
  }
}
