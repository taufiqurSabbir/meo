import 'dart:io';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/gift_bloc/gift_bloc.dart';

class VideoAssetCacheManager {
  static final VideoAssetCacheManager _instance =
      VideoAssetCacheManager._internal();

  factory VideoAssetCacheManager() => _instance;

  VideoAssetCacheManager._internal() {
    _init();
  }

  final Dio _dio = Dio();
  static const String _hiveBoxName = 'video_cache_box';
  Box<String>? _cacheBox;

  Future<void> _init() async {
    await initHive();
  }

  Future<void> initHive() async {
    if (!Hive.isBoxOpen(_hiveBoxName)) {
      Hive.init(EndPoints.localPath);
      _cacheBox = await Hive.openBox<String>(_hiveBoxName);
      // Methods.printLog('[VideoAssetCacheManager] Hive initialized at ${EndPoints.localPath}');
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
      final response = await _dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode == 200 && response.data != null) {
        await file.writeAsBytes(response.data!);
        await _saveCachedAsset(url);
        // Methods.printLog('[VideoAssetCacheManager] Downloaded and cached: $url');
        return file;
      } else {
        // Methods.printLog(
        // '[VideoAssetCacheManager] Download failed with status: ${response.statusCode}');
      }
    } catch (error) {
      // Methods.printLog('[VideoAssetCacheManager] Error downloading: $error');
      di<GiftBloc>().add(const SetVideoVisibilityEvent(isVisible: false));
      di<GiftBloc>().add(const ShowGiftsEvent(
        pathGift: "",
        isShowGift: false,
        giftType: ShowGiftType.mp4,
      ));
    }

    return null;
  }

  Future<File?> downloadWithProgress(String url,
      {Function(int, int)? onReceiveProgress}) async {
    final appPath = getCachePath();
    final cleanKey = extractRelativePath(url);
    final file = File('$appPath/$cleanKey');

    try {
      await file.parent.create(recursive: true);
      final response = await _dio.get<List<int>>(
        url,
        onReceiveProgress: onReceiveProgress,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode == 200 && response.data != null) {
        await file.writeAsBytes(response.data!);
        await _saveCachedAsset(url);
        return file;
      }
    } catch (error) {
      di<GiftBloc>().add(const SetVideoVisibilityEvent(isVisible: false));
      di<GiftBloc>().add(const ShowGiftsEvent(
        pathGift: "",
        isShowGift: false,
        giftType: ShowGiftType.mp4,
      ));
    }

    return null;
  }

  Future<File?> getCachedAsset(String url) async {
    final String uri_ = url.contains('https') ? url : EndPoints.getImage(url);
    final appPath = getCachePath();
    final cleanKey = extractRelativePath(uri_);
    final file = File('$appPath/$cleanKey');

    if (await file.exists()) {
      // Methods.printLog('[VideoAssetCacheManager] Cache hit: $cleanKey');
      return file;
    } else {
      // Methods.printLog('[VideoAssetCacheManager] Cache miss: $cleanKey → downloading...');
      return await _downloadAndCacheAsset(uri_);
    }
  }

  Future<File?> isExistFile(String url) async {
    final String uri_ = url.contains('https') ? url : EndPoints.getImage(url);
    final appPath = getCachePath();
    final cleanKey = extractRelativePath(uri_);
    final file = File('$appPath/$cleanKey');
    return await file.exists() ? file : null;
  }

  Future<Uint8List?> getCachedAssetAsBytes(String url) async {
    final file = await getCachedAsset(url);
    return await file?.readAsBytes();
  }
}
