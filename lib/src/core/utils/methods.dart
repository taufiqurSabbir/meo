import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math' as math;

import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:general/county_code/src/res/country_codes.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/utils/pip_manager.dart';
import 'package:general/src/features/auth/data/model/wabbles_model.dart';
import 'package:general/src/features/auth/domain/entities/multi_images_entity.dart';
import 'package:general/src/features/auth/domain/entities/user_entity.dart';
import 'package:general/src/features/family/presentation/family_member/bloc/change_user_type/change_user_type_bloc.dart';
import 'package:general/src/features/family/presentation/family_member/bloc/remove_family_user/family_remove_user_bloc.dart';
import 'package:general/src/features/family/presentation/family_screen/bloc/show_family/show_family_bloc.dart';
import 'package:general/src/features/games/domain/entities/game_entity.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_badge/user_badges_bloc.dart';
import 'package:general/src/features/pusher/data/data_source/pusher_presence.dart';
import 'package:general/src/features/room/presentation/component/enter_room_pass/enter_room_password.dart';
import 'package:general/src/features/room/presentation/component/pk/counter_time_pk_widget.dart';
import 'package:general/src/features/room/presentation/firebase_controller.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_event.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/presentation/music/bloc/music_bloc.dart';
import 'package:general/src/features/room/presentation/youtube/bloc/youtube/youtube_bloc.dart';
import 'package:general/src/features/room/presentation/youtube/bloc/youtube/youtube_event.dart';
import 'package:general/src/features/room/presentation/youtube/youtube_controller.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/core_managers.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:platform_device_id_plus/platform_device_id.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/auth/domain/entities/my_data_entity.dart';

T parseValue<T>(
  dynamic value,
  T fallback, {
  T Function(dynamic)? customParser,
}) {
  if (value == null) return fallback;

  try {
    if (value is T) return value;

    if (customParser != null) {
      final parsed = customParser(value);
      return parsed;
    }

    // Primitive types
    if (T == int) {
      return (int.tryParse(value.toString()) ?? fallback) as T;
    } else if (T == double) {
      return (double.tryParse(value.toString()) ?? fallback) as T;
    } else if (T == bool) {
      final str = value.toString().toLowerCase();
      if (str == 'true') return true as T;
      if (str == 'false') return false as T;
      return fallback;
    } else if (T == String) {
      return value.toString() as T;
    }

    final jsonString = value is String ? value : jsonEncode(value);
    final decoded = jsonDecode(jsonString);

    if (T.toString() == 'List<String>') {
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList() as T;
      }
    } else if (T.toString() == 'List<int>') {
      if (decoded is List) {
        return decoded.map((e) => int.tryParse(e.toString()) ?? 0).toList()
            as T;
      }
    } else if (T.toString() == 'List<double>') {
      if (decoded is List) {
        return decoded.map((e) => double.tryParse(e.toString()) ?? 0.0).toList()
            as T;
      }
    } else if (T.toString() == 'List<bool>') {
      if (decoded is List) {
        return decoded.map((e) => e.toString().toLowerCase() == 'true').toList()
            as T;
      }
    } else if (T.toString() == 'Map<String, dynamic>') {
      if (decoded is Map<String, dynamic>) return decoded as T;
      if (decoded is Map) {
        return decoded.map((key, val) => MapEntry(key.toString(), val)) as T;
      }
    } else if (T.toString() == 'List<Map<String, dynamic>>') {
      if (decoded is Map) {
        return [decoded.map((k, v) => MapEntry(k.toString(), v))] as T;
      }
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
            .toList() as T;
      }
    }

    // Custom List<TModel> handling
    if (T.toString().startsWith('List<') &&
        T.toString() != 'List<String>' &&
        T.toString() != 'List<int>' &&
        T.toString() != 'List<double>' &&
        T.toString() != 'List<bool>' &&
        T.toString() != 'List<Map<String, dynamic>>') {
      // ✅ Log for List<UserChatModel>
      if (T.toString() == 'List<UserChatModel>') {
        log('parseValue<$T>: Detected List<UserChatModel>');
      }

      if (customParser != null && decoded is List) {
        final list = decoded.map((e) => customParser(e)).toList();
        return list as T;
      }
    }
  } catch (e, s) {
    log('parseValue<$T> error: $e\n$s');
  }

  log('parseValue<$T> fallback: got ${value.runtimeType}, expected $T');
  return fallback;
}

class Methods {
  static final Methods _instance = Methods._internal();

  Methods._internal();

  factory Methods() => _instance;

  static void printLog(String message, {String name = ''}) {
    if (kDebugMode) log(message, name: name);
  }

  static void disconnectPusher() {
    di<FetchUserDataBloc>().add(DisConnectPusherEvents());
  }

  String durationToString(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return [if (duration.inHours > 0) hours, minutes, seconds].join(':');
  }

  Duration stringToDuration(String durationString) {
    final parts = durationString.split(':').map(int.parse).toList();
    if (parts.length == 3) {
      return Duration(hours: parts[0], minutes: parts[1], seconds: parts[2]);
    } else if (parts.length == 2) {
      return Duration(minutes: parts[0], seconds: parts[1]);
    } else {
      return Duration.zero;
    }
  }

  static bool isValidHexColor(String? color) {
    final hexColorRegex = RegExp(r'^#?([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$');
    return color != null &&
        color.isNotEmpty &&
        !color.toLowerCase().contains("default") &&
        hexColorRegex.hasMatch(color);
  }

  static Future<void> applyColorIfValid({
    required String? colorValue,
    required void Function(Color) applyColor,
    required String hiveKey,
  }) async {
    if (isValidHexColor(colorValue)) {
      applyColor(Color(int.parse('${colorValue?.replaceAll('#', '0xFF')}')));
      await HiveManager().saveData(KeysManager.USER_BOX, hiveKey, colorValue);
    }
  }

  static String convertSecondsToMinutesAndSeconds(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '$minutes:$seconds';
  }

  static bool isMe(String id) {
    return MyDataModel.getInstance().id.toString() == id;
  }

  static bool isVideoFile(String path) {
    final videoExtensions = [
      '.mp4',
      '.mov',
      '.avi',
      '.wmv',
      '.flv',
      '.mkv',
      '.webm',
      '.3gp',
      '.mpeg'
    ];

    final extension = path.toLowerCase().split('.').last;
    return videoExtensions.any((ext) => ext.replaceFirst('.', '') == extension);
  }

  Future<int?> getsLastTimeCache(TypesCache typesCache) async {
    if (!Hive.isBoxOpen(KeysManager.Last_Time_Cache_Box)) {
      try {
        await Hive.openBox(KeysManager.Last_Time_Cache_Box);
      } catch (e) {
        // Handle error opening box
        return null;
      }
    }

    final box = Hive.box(KeysManager.Last_Time_Cache_Box);

    switch (typesCache) {
      case TypesCache.wabbles:
        return box.get(StringManager.lastTimeWabbles) as int?;
      case TypesCache.bubble:
        return box.get(StringManager.lastTimeBubbles) as int?;
      case TypesCache.badges:
        return box.get(StringManager.lastTimeAgencyBadges) as int?;
      case TypesCache.gift:
        return box.get(StringManager.lastTimeCacheGift) as int?;
      case TypesCache.frame:
        return box.get(StringManager.lastTimeCacheFrame) as int?;
      case TypesCache.intro:
        return box.get(StringManager.lastTimeCacheEntro) as int?;
      case TypesCache.extra:
        return box.get(StringManager.lastTimeCacheExtra) as int?;
      case TypesCache.emojie:
        return box.get(StringManager.lastTimeCacheEmojie) as int?;
      case TypesCache.banner:
        return box.get(StringManager.lastTimeCacheBanner) as int?;
      case TypesCache.games:
        return box.get(StringManager.lastTimeCacheGames) as int?;
      case TypesCache.color:
        return box.get(StringManager.lastTimeCacheColors) as int?;
      case TypesCache.boom:
        return box.get(StringManager.lastTimeCacheSuperBoomVideos) as int?;
    }
  }

  Future<void> saveCurrentUtcTimeToCache(TypesCache typesCache) async {
    final box = Hive.box(KeysManager.Last_Time_Cache_Box);
    final currentUtcTimestamp =
        DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;

    switch (typesCache) {
      case TypesCache.wabbles:
        await box.put(StringManager.lastTimeWabbles, currentUtcTimestamp);
        break;
      case TypesCache.bubble:
        await box.put(StringManager.lastTimeBubbles, currentUtcTimestamp);
        break;
      case TypesCache.badges:
        await box.put(StringManager.lastTimeAgencyBadges, currentUtcTimestamp);
        break;
      case TypesCache.gift:
        await box.put(StringManager.lastTimeCacheGift, currentUtcTimestamp);
        break;
      case TypesCache.frame:
        await box.put(StringManager.lastTimeCacheFrame, currentUtcTimestamp);
        break;
      case TypesCache.intro:
        await box.put(StringManager.lastTimeCacheEntro, currentUtcTimestamp);
        break;
      case TypesCache.extra:
        await box.put(StringManager.lastTimeCacheExtra, currentUtcTimestamp);
        break;
      case TypesCache.emojie:
        await box.put(StringManager.lastTimeCacheEmojie, currentUtcTimestamp);
        break;
      case TypesCache.banner:
        await box.put(StringManager.lastTimeCacheBanner, currentUtcTimestamp);
        break;
      case TypesCache.games:
        await box.put(StringManager.lastTimeCacheGames, currentUtcTimestamp);
        break;
      case TypesCache.boom:
        await box.put(
            StringManager.lastTimeCacheSuperBoomVideos, currentUtcTimestamp);
        break;
      case TypesCache.color:
        await box.put(StringManager.lastTimeCacheColors, currentUtcTimestamp);
    }
  }

  static String formatCompactNumber(int number) {
    String format(double n, String suffix) {
      final value = n.toStringAsFixed(1);
      return value.endsWith('.0')
          ? '${value.substring(0, value.length - 2)}$suffix'
          : '$value$suffix';
    }

    if (number >= 1000000000000) {
      return format(number / 1000000000000, 'T');
    } else if (number >= 1000000000) {
      return format(number / 1000000000, 'B');
    } else if (number >= 1000000) {
      return format(number / 1000000, 'M');
    } else if (number >= 1000) {
      return format(number / 1000, 'K');
    } else {
      return number.toString();
    }
  }

  static Future<void> setDataRooms({
    required Map<String, dynamic> data,
    required String id,
  }) async {
    final hive = HiveManager();

    await hive.saveData<Map<String, dynamic>>(
      KeysManager.ROOMS_BOX,
      id,
      data,
    );
  }

  static String formatDate(String dateString, {String locale = 'en'}) {
    final DateTime dateTime = DateTime.parse(dateString);
    final DateFormat formatter = DateFormat('MMMM d, y', locale);
    return formatter.format(dateTime);
  }

  static String timeAgo(DateTime dateTime) {
    final Duration difference = DateTime.now().difference(dateTime);
    if (difference.inSeconds < 60) {
      return '${difference.inSeconds} seconds ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()} weeks ago';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()} months ago';
    } else {
      return '${(difference.inDays / 365).floor()} years ago';
    }
  }

  static String formatTime(String dateStr) {
    if (dateStr.trim().isEmpty) return '';

    String languageCode = HiveManager()
            .getData<String>(KeysManager.USER_BOX, KeysManager.LANG_CODE_KEY) ??
        'en';

    try {
      DateTime date;
      String trimmed = dateStr.trim();

      if (trimmed.contains('AM') || trimmed.contains('PM')) {
        date = DateTime.tryParse(trimmed) ??
            DateFormat('yyyy-MM-dd hh:mm:ss a', 'en_US').parse(trimmed);
      } else {
        date = DateFormat('yyyy-MM-dd HH:mm:ss').parse(trimmed);
      }

      if (languageCode == 'ar') {
        return DateFormat('yyyy-MM-dd hh:mm a', 'ar').format(date);
      } else {
        return DateFormat('yyyy-MM-dd hh:mm a', 'en').format(date);
      }
    } catch (_) {
      return dateStr;
    }
  }

  static isCheckInternet() async {
    try {
      var result = await InternetAddress.lookup("google.com");
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
    } on SocketException catch (_) {
      return false;
    }
  }

  static Map<String, dynamic> fetchRoom({required String id}) {
    final hive = HiveManager();

    final rawData = hive.getData<Map>(KeysManager.ROOMS_BOX, id);

    if (rawData == null) return {};

    return rawData.map((key, value) => MapEntry(key.toString(), value));
  }

  Future<XFile> compressFile({
    required XFile? xFile,
    int quality = 70,
  }) async {
    if (xFile == null) throw Exception("File is null");

    final originalPath = xFile.path;
    final file = File(originalPath);

    log("image before compressed -----> ${(file.lengthSync() / (1024 * 1024)).toStringAsFixed(2)} MB");

    final dir = await getTemporaryDirectory();

    final targetPath = path.join(
      dir.path,
      "compressed_${path.basenameWithoutExtension(originalPath)}.jpg",
    );

    final compressedFile = await FlutterImageCompress.compressAndGetFile(
      originalPath,
      targetPath,
      quality: quality,
      format: CompressFormat.jpeg,
    );

    if (compressedFile == null) throw Exception("Compression failed");

    log("image after compressed ------> ${(File(compressedFile.path).lengthSync() / (1024 * 1024)).toStringAsFixed(2)} MB");

    return XFile(compressedFile.path);
  }

  String formatDateTime({
    required String dateTime,
    String format = 'E, d MMM yyyy HH:mm',
    String locale = 'ar',
  }) {
    if (dateTime.isEmpty) {
      return '';
    }

    try {
      String normalizedDateTime = dateTime.replaceAll('-', '/');

      DateTime parsedDateTime = DateFormat('dd/MM/yyyy HH:mm:ss')
          .parse(normalizedDateTime, true)
          .toLocal();

      DateFormat formatter = DateFormat(format, locale);
      return formatter.format(parsedDateTime);
    } catch (e) {
      return '';
    }
  }

  Future<String> getCurrentTimeZone() async {
    DateTime dateTimeNow = DateTime.now();
    return dateTimeNow.timeZoneName;
  }

  static void showToast(
    BuildContext context, {
    String message = '',
    bool isError = false,
    bool isLoading = false,
  }) {
    final overlayState = Navigator.of(context).overlay;
    if (overlayState == null) return;

    final animationController = AnimationController(
      vsync: overlayState,
      duration: const Duration(milliseconds: 300),
    );

    final fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeInOut,
    );

    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 100.0.h,
        left: 50.w,
        right: 50.w,
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: Material(
            color: ColorManager.transparent,
            borderRadius: MediaQuery.sizeOf(context).width.radius,
            child: FadeTransition(
              opacity: fadeAnimation,
              child: IntrinsicWidth(
                child: Container(
                  padding:
                      context.paddingSymmetric(vertical: 7.5, horizontal: 15),
                  decoration: BoxDecoration(
                    color: isLoading
                        ? ColorManager.black
                        : isError
                            ? ColorManager.redAccount
                            : const Color(0xFF43A047),
                    borderRadius: MediaQuery.sizeOf(context).width.radius,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isLoading)
                        Padding(
                          padding: context.paddingSymmetric(horizontal: 7.5),
                          child: const LoadingWidget(),
                        )
                      else
                        Image.asset(
                          AssetsManager.logo,
                          height: 30.h,
                          width: 30.w,
                        ),
                      10.wBox,
                      Expanded(
                        child: TextWidget(
                          isLoading ? StringManager.pleaseWait_.tr() : message,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.bodyMedium
                              .colorExt(ColorManager.whiteColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlayState.insert(overlayEntry);
    animationController.forward();

    Future.delayed(const Duration(seconds: 2), () {
      animationController.reverse().then((_) {
        overlayEntry.remove();
        animationController.dispose();
      });
    });
  }

  String formatTimestampWithoutSeconds(String? timestamp) {
    if (timestamp == '') {
      return '';
    } else if (timestamp != null) {
      DateTime dateTime = DateTime.parse(timestamp);
      String formattedDate =
          "${dateTime.year}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.day.toString().padLeft(2, '0')}";
      String formattedTime =
          "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
      return "$formattedDate $formattedTime";
    } else {
      return '';
    }
  }

  String formatMomentPostedDateTime(String dateTimeStr) {
    DateTime now = DateTime.now();
    DateTime dateTime = DateTime.parse(dateTimeStr);
    Duration difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return DateFormat('HH:mm', 'en_US').format(dateTime);
    } else if (dateTime.year == now.year) {
      return DateFormat('MM-dd HH:mm', 'en_US').format(dateTime);
    } else {
      return DateFormat('yyyy-MM-dd HH:mm', 'en_US').format(dateTime);
    }
  }

  void userProfileNavigator({
    required BuildContext context,
    String? userId,
    UserEntity? user_,
    bool isPushAndRemoveUntil = false,
    bool comesFromRoom = false,
  }) {
    if (userId == null && user_ == null) {
      if (isPushAndRemoveUntil) {
        Navigator.popAndPushNamed(
          context,
          Routes.userProfile,
          arguments: UserProfileParameter(
            comesFromRoom: comesFromRoom,
          ),
        );
      } else {
        Navigator.pushNamed(
          context,
          Routes.userProfile,
          arguments: UserProfileParameter(
            comesFromRoom: comesFromRoom,
          ),
        );
      }
    } else if (userId == MyDataModel.getInstance().id.toString()) {
      if (isPushAndRemoveUntil) {
        Navigator.pushReplacementNamed(
          context,
          Routes.userProfile,
          arguments: UserProfileParameter(
            comesFromRoom: comesFromRoom,
            userData: MyDataModel.getInstance()
                .convertMyDataEntityToUserEntity(MyDataModel.getInstance()),
          ),
        );
      } else {
        Navigator.pushNamed(
          context,
          Routes.userProfile,
          arguments: UserProfileParameter(
            comesFromRoom: comesFromRoom,
            userData: MyDataModel.getInstance()
                .convertMyDataEntityToUserEntity(MyDataModel.getInstance()),
          ),
        );
      }
    } else if (userId != null) {
      if (isPushAndRemoveUntil) {
        Navigator.pushReplacementNamed(context, Routes.userProfile,
            arguments: UserProfileParameter(
              comesFromRoom: comesFromRoom,
              userId: userId,
            ));
      } else {
        Navigator.pushNamed(context, Routes.userProfile,
            arguments: UserProfileParameter(
              comesFromRoom: comesFromRoom,
              userId: userId,
            ));
      }
    } else {
      if (isPushAndRemoveUntil) {
        Navigator.popAndPushNamed(
          context,
          Routes.userProfile,
          arguments: UserProfileParameter(
            comesFromRoom: comesFromRoom,
            userData: user_,
          ),
        );
      } else {
        Navigator.pushNamed(
          context,
          Routes.userProfile,
          arguments: UserProfileParameter(
            comesFromRoom: comesFromRoom,
            userData: user_,
          ),
        );
      }
    }
  }

  static String getLang() {
    return HiveManager()
            .getData<String>(KeysManager.USER_BOX, KeysManager.LANG_CODE_KEY) ??
        'en';
  }

  static bool isUserUnder18(DateTime birthDate) {
    final today = DateTime.now();
    final age = today.year - birthDate.year;
    if (birthDate.month > today.month ||
        (birthDate.month == today.month && birthDate.day > today.day)) {
      return age - 1 < 18;
    }

    return age < 18;
  }

  static showCupertinoDatePicker({
    required BuildContext context,
    DateTime? initialDateTime,
    required ValueChanged<DateTime> onDateTimeChanged,
    void Function()? onConfirm,
  }) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 300.h,
        width: ScreenUtil().screenWidth,
        color: ColorManager.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ButtonWidget(
                  title: StringManager.cancel.tr(),
                  fontSize: 14,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  width: ScreenUtil().screenWidth * 0.3,
                  fontWeight: FontWeight.w500,
                  titleColor: ColorManager.lightDarkText,
                  backgroundColor: ColorManager.transparent,
                ),
                TextWidget(
                  StringManager.modifyBirthday.tr(),
                  style: context.bodyMedium
                      .size(16)
                      .bold
                      .colorExt(ColorManager.blackColor),
                ),
                ButtonWidget(
                  title: StringManager.confirm.tr(),
                  fontSize: 14,
                  onPressed: onConfirm ?? () => Navigator.pop(context),
                  width: ScreenUtil().screenWidth * 0.3,
                  fontWeight: FontWeight.w500,
                  titleColor: ColorManager.lightDarkText,
                  backgroundColor: ColorManager.transparent,
                ),
              ],
            ),
            Expanded(
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: context.titleLarge
                        .colorExt(
                          ColorManager.primary,
                        )
                        .size(16)
                        .w500,
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: initialDateTime ?? DateTime.now(),
                  onDateTimeChanged: (DateTime value) =>
                      onDateTimeChanged(value),
                ),
              ),
            ),
            20.hBox,
          ],
        ),
      ),
    );
  }

  bool get isLanguageArabic {
    return di<SharedPreferences>().getString("languagne") == "ar";
  }

  void showWaringGifDialog() {
    final context = navKey.currentContext!;
    showDialog(
      context: context,
      builder: (_) {
        return AnimatedDialog(
          title: StringManager.warningGif.tr(),
          isUpdateDialog: false,
          description: StringManager.subttitelGif.tr(),
          onTap: () {
            Navigator.pop(context);
          },
        );
      },
    );
  }

  Future<String?> initPlatformState() async {
    String? deviceId;
    try {
      deviceId = await PlatformDeviceId.getDeviceId;
    } on PlatformException {
      deviceId = 'failed_to_get_deviceId';
    }

    return deviceId;
  }

  static showCupertinoCountriesPicker({
    required BuildContext context,
    required ValueChanged<int> onChanged,
    required List<Widget> children,
    required bool isFirstOpen,
    bool isPayment = false,
  }) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250.h,
        width: ScreenUtil().screenWidth,
        color: ColorManager.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ButtonWidget(
                  title: StringManager.cancel.tr(),
                  fontSize: 14,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  width: ScreenUtil().screenWidth * 0.3,
                  fontWeight: FontWeight.w500,
                  titleColor: ColorManager.lightDarkText,
                  backgroundColor: ColorManager.transparent,
                ),
                TextWidget(
                  isPayment == true
                      ? StringManager.payment.tr()
                      : StringManager.country.tr(),
                  style: context.bodyMedium
                      .size(16)
                      .bold
                      .colorExt(ColorManager.blackColor),
                ),
                ButtonWidget(
                  title: StringManager.confirm.tr(),
                  fontSize: 14,
                  onPressed: () {
                    di<EditInformationBloc>().add(
                      const EditInformationEvent(),
                    );
                    Navigator.pop(context);
                  },
                  width: ScreenUtil().screenWidth * 0.3,
                  fontWeight: FontWeight.w500,
                  titleColor: ColorManager.lightDarkText,
                  backgroundColor: ColorManager.transparent,
                ),
              ],
            ),
            Expanded(
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle:
                        context.titleLarge.size(16).w500.copyWith(
                              fontFamily: StringManager.fontFamily,
                              color: ColorManager.lightDarkText,
                            ),
                  ),
                ),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: CupertinoPicker(
                    itemExtent: 40,
                    scrollController: isFirstOpen == true
                        ? FixedExtentScrollController(
                            initialItem: -1,
                          )
                        : null,
                    selectionOverlay:
                        const CupertinoPickerDefaultSelectionOverlay(
                      background: ColorManager.transparent,
                    ),
                    onSelectedItemChanged: onChanged,
                    children: children,
                  ),
                ),
              ),
            ),
            20.hBox,
          ],
        ),
      ),
    );
  }

  static showCupertinoGenderPicker({
    required BuildContext context,
    required ValueChanged<int> onChanged,
  }) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 180.h,
        width: ScreenUtil().screenWidth,
        color: ColorManager.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ButtonWidget(
                  title: StringManager.cancel.tr(),
                  fontSize: 14,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  width: ScreenUtil().screenWidth * 0.3,
                  fontWeight: FontWeight.w500,
                  titleColor: ColorManager.lightDarkText,
                  backgroundColor: ColorManager.transparent,
                ),
                TextWidget(
                  StringManager.modifyGender.tr(),
                  style: context.bodyMedium
                      .size(16)
                      .bold
                      .colorExt(ColorManager.blackColor),
                ),
                ButtonWidget(
                  title: StringManager.confirm.tr(),
                  fontSize: 14,
                  onPressed: () {
                    di<EditInformationBloc>().add(
                      const EditInformationEvent(),
                    );
                    Navigator.pop(context);
                  },
                  width: ScreenUtil().screenWidth * 0.3,
                  fontWeight: FontWeight.w500,
                  titleColor: ColorManager.lightDarkText,
                  backgroundColor: ColorManager.transparent,
                ),
              ],
            ),
            Expanded(
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: context.titleLarge.size(16).w500,
                  ),
                ),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: CupertinoPicker(
                    itemExtent: 40,
                    selectionOverlay:
                        const CupertinoPickerDefaultSelectionOverlay(
                      background: ColorManager.transparent,
                    ),
                    onSelectedItemChanged: onChanged,
                    scrollController: FixedExtentScrollController(
                      initialItem: -1,
                    ),
                    children: [
                      TextWidget(
                        StringManager.male.tr(),
                        style: context.bodyLarge
                            .colorExt(ColorManager.primary)
                            .size(16),
                      ),
                      TextWidget(
                        StringManager.female.tr(),
                        style: context.bodyLarge
                            .colorExt(ColorManager.primary)
                            .size(16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            20.hBox,
          ],
        ),
      ),
    );
  }

  static showCupertinoActionPicker({
    required BuildContext context,
    required bool amITheOwner,
    required bool amIAnAdmin,
    required int familyStatus,
    required String userId,
    required String familyId,
  }) {
    final List<String> options = [];

    if (di<ShowFamilyBloc>().state.showFamilyEntity?.amIOwner ?? false) {
      // Owner can remove both admins and members
      if (familyStatus == 1) {
        options.add(StringManager.removeAdmin);
      } else {
        options.add(StringManager.addAdmin);
      }
      options.add(StringManager.deleteMember);
    } else if (di<ShowFamilyBloc>().state.showFamilyEntity?.amIAdmin ?? false) {
      if (MyDataModel.getInstance().id.toString() == userId) {
        options.add(StringManager.removeAdmin);
        options.add(StringManager.deleteMember);
      } else if (familyStatus != 1) {
        options.add(StringManager.deleteMember);
      }
    }

    if (options.isEmpty) {
      return;
    }

    int selectedIndex = 0; // Default to the first item

    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250.h,
        width: ScreenUtil().screenWidth,
        color: ColorManager.scaffoldBackgroundColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            ButtonWidget(
              title: StringManager.confirm.tr(),
              onPressed: () {
                Navigator.pop(context); // Close the picker
                if (options[selectedIndex] == StringManager.removeAdmin ||
                    options[selectedIndex] == StringManager.addAdmin) {
                  di<ChangeUserTypeBloc>().add(ChangeUserTypeEvent(
                    userId: userId,
                    type: options[selectedIndex] == StringManager.removeAdmin
                        ? '0'
                        : '1',
                    familyId: familyId,
                  ));
                } else if (options[selectedIndex] ==
                    StringManager.deleteMember) {
                  di<FamilyRemoveUserBloc>().add(RemoverFamilyUser(
                    uId: userId,
                    familyId: familyId,
                  ));
                }
              },
              width: ScreenUtil().screenWidth * 0.25,
              titleColor: ColorManager.primary,
              backgroundColor: ColorManager.transparent,
            ),
            Expanded(
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: context.titleLarge.w500.copyWith(
                      fontFamily: StringManager.fontFamily,
                    ),
                  ),
                ),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: CupertinoPicker(
                    itemExtent: 40,
                    onSelectedItemChanged: (index) {
                      selectedIndex = index;
                    },
                    children: options
                        .map((option) => TextWidget(
                              option,
                              style: context.bodyLarge,
                            ))
                        .toList(),
                  ),
                ),
              ),
            ),
            20.hBox,
          ],
        ),
      ),
    );
  }

  static String formattedTime({required int seconds}) {
    int sec = seconds % 60;
    int min = (seconds / 60).floor();
    String minute = min.toString().length <= 1 ? "0$min" : "$min";
    String second = sec.toString().length <= 1 ? "0$sec" : "$sec";
    return "$minute : $second";
  }

  static Future<void> saveUserToken({String? token_}) async {
    final hive = HiveManager();
    if (token_ != null) {
      await hive.saveData<String>(
        KeysManager.USER_BOX,
        KeysManager.TOKEN_KEY,
        token_,
      );
    } else {
      await hive.saveData<String>(
        KeysManager.USER_BOX,
        KeysManager.TOKEN_KEY,
        token_ ?? "",
      );
    }
  }

  static String getUserToken() {
    final hive = HiveManager();
    String token =
        hive.getData<String>(KeysManager.USER_BOX, KeysManager.TOKEN_KEY) ?? "";
    if (token != '') {
      isAuthenticated = true;
    } else {
      isAuthenticated = false;
    }
    return token;
  }

  static Future<void> saveUserLoginAccountIdToken({
    required String token,
    required String accountId,
  }) async {
    final rawMap = HiveManager().getData(
          KeysManager.USER_BOX,
          KeysManager.LOGIN_ACCOUNTS_KEY,
          defaultValue: {},
        ) ??
        {};

    final tokensMap = <String, String>{
      for (var entry in rawMap.entries)
        entry.key.toString(): entry.value.toString()
    };

    tokensMap[accountId] = token;

    await HiveManager().saveData(
      KeysManager.USER_BOX,
      KeysManager.LOGIN_ACCOUNTS_KEY,
      tokensMap,
    );
  }

  void checkIfRoomHasPassword({
    required BuildContext context,
    required RoomEntity roomData,
    bool? isGame,
    bool? isFomHome,
    bool? isLive,
    GameDataEntity? gameDataEntity,
  }) {
    if (HomePage.isConnectToInternet) {
      if (roomData.passwordStatus! &&
          (roomData.ownerId != MyDataModel.getInstance().id)) {
        showDialog(
          context: context,
          builder: (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30.r),
            ),
            insetPadding: const EdgeInsets.symmetric(horizontal: 30),
            child: EnterRoomPasswordScreen(
              roomId: roomData.id.toString(),
              isLive: isLive ?? false,
            ),
          ),
        );
      } else {
        Future.delayed(
          const Duration(milliseconds: 1000),
          () {
            enterRoom(
              context: context,
              roomData: roomData,
              isLocked: false,
              isFomHome: isFomHome,
              isGame: isGame,
              isLive: isLive ?? false,
              gameDataEntity: gameDataEntity,
            );
          },
        );
      }
    } else {
      Methods.showToast(
        context,
        isError: true,
        message: StringManager.unableToConnect.tr(),
      );
    }
  }

  void enterRoom({
    required BuildContext context,
    required RoomEntity roomData,
    required bool isLocked,
    bool? isGame,
    bool? isFomHome,
    required bool isLive,
    GameDataEntity? gameDataEntity,
  }) async {
    if (RoomData.instance.inRoom) {
      if ((RoomData.instance.room.id == roomData.id) && !isLocked) {
        if (LayoutPage.isKeepInRoom.value == true) {
          Navigator.pushNamed(
            navKey.currentContext!,
            isLive ? Routes.singleVideoHomeScreen : Routes.roomScreen,
            arguments: RoomParameter(
                myDataModel: MyDataModel.getInstance(),
                isLocked: true,
                isHost: MyDataModel.getInstance().id.toString() ==
                    RoomData.instance.room.ownerId.toString(),
                roomId: RoomData.instance.room.id.toString(),
                ownerId: RoomData.instance.room.ownerId.toString(),
                isGame: isGame,
                gameDataEntity: gameDataEntity,
                specialIdImage: MyDataModel.getInstance().specialIdImage,
                imageColorEntity: MyDataModel.getInstance().imageColorEntity),
          );
        } else {
          Navigator.pop(navKey.currentContext!);
        }
      } else {
        if (isFomHome ?? false) {
          Navigator.popUntil(
            navKey.currentState!.context,
            (route) {
              return route.settings.name == Routes.layout;
            },
          );
          Future.delayed(const Duration(milliseconds: 1000));
        }

        exitFromRoom(
          RoomData.instance.room.ownerId.toString(),
          RoomData.instance.room.id!,
          navKey.currentState!.context,
          callback: () async {
            final roomDataById = Methods.fetchRoom(
              id: roomData.id.toString(),
            );

            RoomData.instance.room = roomDataById.toString() != "{}"
                ? EnterRoomModel(
                    ownerId: roomDataById['ownerId'],
                    id: roomDataById['id'],
                    roomName: roomDataById['name'],
                    roomCover: roomDataById['cover'],
                    roomBackground: roomDataById['background'],
                    mode: roomDataById['mode'],
                    uuidOwnerRoom: roomDataById['uuid'],
                    giftPrice: roomDataById['giftPrice'],
                    roomIntro: roomDataById['roomIntro'],
                    roomRule: roomDataById['roomRule'] ?? "",
                  )
                : EnterRoomModel(
                    ownerId: roomData.ownerId,
                    id: roomData.id,
                    roomName: roomData.name,
                    roomCover: roomData.cover,
                    roomIntro: roomData.roomIntro,
                    roomRule: roomData.roomRule ?? "",
                    roomBackground: roomData.roomBackground,
                    mode: roomData.mode,
                    giftPrice: roomData.giftPrice,
                    uuidOwnerRoom: roomData.uuidOwnerRoom,
                  );

            Future.delayed(
              const Duration(milliseconds: 1000),
              () {
                Navigator.pushNamed(
                  navKey.currentState!.context,
                  isLive ? Routes.singleVideoHomeScreen : Routes.roomScreen,
                  arguments: RoomParameter(
                    roomId: roomData.id.toString(),
                    ownerId: roomData.ownerId.toString(),
                    myDataModel: MyDataModel.getInstance(),
                    isLocked: isLocked,
                    isHost: MyDataModel.getInstance().id == roomData.ownerId,
                    specialIdImage: roomData.ownerSpecialId,
                    imageColorEntity: roomData.ownerImageColor,
                  ),
                );
              },
            );
          },
        );
      }
    } else {
      LayoutPage.isKeepInRoom.value = false;
      final roomDataById = Methods.fetchRoom(
        id: roomData.id.toString(),
      );

      if (!isLocked) {
        RoomData.instance.room = roomDataById.toString() != "{}"
            ? EnterRoomModel(
                ownerId: roomDataById['ownerId'],
                id: roomDataById['id'],
                roomName: roomDataById['name'],
                roomCover: roomDataById['cover'],
                roomBackground: roomDataById['background'],
                mode: roomDataById['mode'],
                roomIntro: roomDataById['roomIntro'],
                uuidOwnerRoom: roomDataById['uuid'],
                giftPrice: roomDataById['gift_price'],
                ownerSpecialId: roomDataById['ownerSpecialId'],
                roomRule: roomDataById['roomRule'] ?? "",
                ownerImageColor:
                    ImageColorEntity(color: roomDataById['ownerIdColors']),
              )
            : EnterRoomModel(
                ownerId: roomData.ownerId,
                id: roomData.id,
                roomIntro: roomData.roomIntro,
                roomName: roomData.name,
                roomCover: roomData.cover,
                roomRule: roomData.roomRule ?? "",
                roomBackground: roomData.roomBackground,
                mode: roomData.mode,
                giftPrice: roomData.giftPrice,
                ownerSpecialId: roomData.ownerSpecialId,
                uuidOwnerRoom: roomData.uuidOwnerRoom,
                ownerImageColor: roomData.ownerImageColor,
              );
      }
      Future.delayed(
        const Duration(milliseconds: 0),
        () {
          Navigator.pushNamed(
            navKey.currentState!.context,
            isLive ? Routes.singleVideoHomeScreen : Routes.roomScreen,
            arguments: RoomParameter(
              roomId: roomData.id.toString(),
              ownerId: roomData.ownerId.toString(),
              myDataModel: MyDataModel.getInstance(),
              isLocked: isLocked,
              isHost: MyDataModel.getInstance().id == roomData.ownerId,
              isGame: isGame,
              gameDataEntity: gameDataEntity,
              specialIdImage: MyDataModel.getInstance().id == roomData.ownerId
                  ? MyDataModel.getInstance().specialIdImage
                  : roomData.ownerSpecialId,
              imageColorEntity: MyDataModel.getInstance().id == roomData.ownerId
                  ? MyDataModel.getInstance().imageColorEntity
                  : roomData.ownerImageColor,
            ),
          );
        },
      );
    }
  }

  Future<void> exitFromRoom(
    String ownerId,
    int roomId,
    BuildContext context, {
    VoidCallback? callback,
  }) async {
    // RoomService().stop();
    // 1️⃣ Handle Cinema Mode and video cleanup
    GiftController().normalGiftsToShow = [];
    
    di<LuckyGiftWinBloc>().add(const ClearLuckyWinEvent());
    await LuckyCandyState()
        .endAllLuckyGift(context: navKey.currentState!.context);
    await Future.delayed(const Duration(milliseconds: 1000));

    if (MainController.streamType.value == 'audio') {
      di<MusicAudioBloc>().add(const DestroyMusicAudioListEvent());
      if (RoomData.instance.kLayoutMode == LayoutMode.cinemaMode) {
        di<YoutubeBloc>().add(const DisposeViewYoutubeVideoEvent());
        if (ownerId == MyDataModel.getInstance().id.toString()) {
          sendZegoMap(data: {"message": 'endVideo'});
        }
      }
    }

    YouTubeController.isCinemaMode.value = false;
    YouTubeController.firstVideo = true;

    // 2️⃣ Update Blocs and general app state
    di<OnRoomBloc>().add(ExitRoomEvent(roomId: roomId.toString()));
    di<UserBadgesBloc>().add(const InitialUserBadges());
    di<GiftBloc>().add(const ShowBannerEvent(show: false));
    di<LuckyGiftAnaimationManagerBloc>()
        .add(const InitLuckyGiftAnaimationManagerEvent());
    di<AlphaGiftManagerBloc>().add(const EndAlphaGift());
    di<GiftBloc>().add(
      const ShowGiftsEvent(
        pathGift: "",
        isShowGift: false,
        giftType: ShowGiftType.svga,
      ),
    );

    try {
      // 3️⃣ Update Firebase and Pusher
      FirebaseController().userLeave(MyDataModel.getInstance().id!);
      FirebaseController().dispose();
      PusherService().disconnectPusher(roomId);
    } catch (_) {}

    // 4️⃣ Clear room data and reset local state
    RoomData.instance.roomDataUpdates = {
      'room_intro': '',
      'room_name': '',
      'room_img': '',
      'room_type': ''
    };
    RoomData.instance.inRoom = false;
    LayoutPage.isKeepInRoom.value = false;
    RoomData.instance.isShowGameBanner.value = false;
    RoomData.instance.unavailableSeats.value.clear();
    RoomData.instance.localUsersInRoom = {};
    RoomData.instance.isCharismaVisible.value = false;
    RoomData.instance.isError.value = false;
    RoomData.instance.adminsInRoom.clear();

    // 5️⃣ Clear Gift and PK controllers
    GiftUser.userOnMicsForGifts.clear();
    LuckyGiftController.instance.tempLuckyGiftData = [];
    SuperBoomController.roomBoomLevel.value = 0;
    SuperBoomController.isSuperBoomVisible.value = false;
    muteAllRoomVisitor = false;

    PkController.timeMinutePK = 0;
    PkController.timeSecondPK = 0;
    PkController.isPK.value = false;
    PkController.showPK.value = false;
    PKWidget.isStartPK.value = false;
    PkController.scoreTeam2 = 0;
    PkController.precantgeTeam1 = 0.5;
    PkController.precantgeTeam2 = 0.5;
    PkController.scoreTeam1 = 0;
    PkController.winRedTeam = false;
    PkController.winBlueTeam = false;
    PkController.updatePKNotifier.value = 0;

    if (di<SetTimerPK>().timer != null) {
      di<SetTimerPK>().timer?.cancel();
    }

    // 6️⃣ Leave Zego room and logout
    if (MainController.streamType.value == "single_live") {
      MainController().exitChannel(
        context: context,
        userId: MyDataModel.getInstance().id ?? 0,
        roomId: roomId.toString(),
      );
      RoomBackground.imgBackground.value = "";
      RoomData.instance.room = EnterRoomModel();
      callback?.call();
    } else {
      PiPManager.enableAutoPiP(false);

      ZegoLiveAudioRoomManagers().uninitPluginAndManagers();

      ZegoUIKitPrebuiltLiveAudioRoomController().private.uninitByPrebuilt();
      ZegoUIKitPrebuiltLiveAudioRoomController()
          .seat
          .private
          .uninitByPrebuilt();
      ZegoUIKitPrebuiltLiveAudioRoomController()
          .room
          .private
          .uninitByPrebuilt();
      ZegoUIKitPrebuiltLiveAudioRoomController()
          .user
          .private
          .uninitByPrebuilt();
      ZegoUIKitPrebuiltLiveAudioRoomController()
          .audioVideo
          .private
          .uninitByPrebuilt();
      ZegoUIKitPrebuiltLiveAudioRoomController()
          .seat
          .speaker
          .leave(showDialog: false);
      ZegoUIKit.instance.logout();
      final leaveResult = await ZegoUIKit.instance.leaveRoom();
      // 7️⃣ Remove Room Background
      RoomBackground.imgBackground.value = "";

      RoomData.instance.room = EnterRoomModel();
      // 8️⃣ Execute callback if successful, otherwise log error
      if (leaveResult.errorCode == 0) {
        callback?.call();
      } else {
        log(
          "Failed to leave room: ${leaveResult.errorCode}",
          name: "exit_room",
        );
      }
    }
  }

  void showCompleteInfoDialog(BuildContext context, FetchUserDataState state) {
    bool isShowDialog = true;

    List<dynamic> userValues = [
      state.userEntity?.name,
      state.userEntity?.country?.name,
      state.userEntity?.profile?.gender,
      state.userEntity?.profile?.image,
      state.userEntity?.profile?.birthday,
      state.userEntity?.bio,
      state.userEntity?.multiImages,
    ];

    int countAvailable(List<dynamic> values) {
      return values.where((value) {
        if (value == null) return false;
        if (value is String && value.trim().isEmpty) return false;
        if (value is List<MultiImagesEntity> && value.isEmpty) return false;
        return true;
      }).length;
    }

    double calculatePercentage(List<dynamic> values, {int total = 7}) {
      int available = countAvailable(values);
      return (available / total) * 100;
    }

    bool shouldShowDialog = calculatePercentage(userValues) < 100;

    if (isShowDialog && shouldShowDialog) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) => AnimatedDialog(
          showIcon: false,
          title: StringManager.completeYourInfoData.tr(),
          description: StringManager.addImageCountry.tr(),
          conText: StringManager.ok.tr(),
          isHideConfirm: false,
          isUpdateDialog: true,
          onTapCancel: () {
            Navigator.pop(
              navKey.currentState!.context,
            );
            isShowDialog = false;
          },
          onTap: () {
            Navigator.pop(
              navKey.currentState!.context,
            );

            bool isBasicInfoComplete =
                state.userEntity?.name?.toString().trim().isNotEmpty == true &&
                    state.userEntity?.country?.name
                            ?.toString()
                            .trim()
                            .isNotEmpty ==
                        true &&
                    state.userEntity?.profile?.gender
                            ?.toString()
                            .trim()
                            .isNotEmpty ==
                        true &&
                    state.userEntity?.profile?.image
                            ?.toString()
                            .trim()
                            .isNotEmpty ==
                        true &&
                    state.userEntity?.profile?.birthday
                            ?.toString()
                            .trim()
                            .isNotEmpty ==
                        true &&
                    state.userEntity?.bio?.toString().trim().isNotEmpty == true;
            if (isBasicInfoComplete) {
              Navigator.pushNamed(
                navKey.currentState!.context,
                Routes.addMultiPicture,
              );
            } else {
              Navigator.pushNamed(
                navKey.currentState!.context,
                Routes.editProfile,
                arguments: state.userEntity,
              );
            }
            isShowDialog = false;
          },
          child: Padding(
            padding: context.paddingAll(20),
            child: CircularPercentIndicator(
              backgroundColor: ColorManager.levelColor,
              percent: calculatePercentage(userValues) / 100,
              radius: 70.r,
              lineWidth: 14.w,
              animateFromLastPercent: true,
              addAutomaticKeepAlive: true,
              progressColor: ColorManager.primary,
              curve: Curves.ease,
              center: TextWidget(
                "${calculatePercentage(userValues).toInt()}%",
                style: context.bodyMedium,
              ),
            ),
          ),
        ),
      ).then((_) {
        isShowDialog = false;
      });
    }
  }

  bool isValidNumber({required String iso, required String number}) {
    // Find the country in the list
    final country = countryCodes.firstWhere(
      (c) => c['iso2_cc'] == iso.toUpperCase(),
      orElse: () => {},
    );

    if (country.isEmpty) {
      return false;
    }

    if (iso == 'ID') {
      return _validateIndonesianNumber(number, iso);
    }

    final countryCode = country['e164_cc'];
    final example = country['example'];

    // Remove any non-digit characters
    String cleanedNumber = number.replaceAll(RegExp(r'[^0-9]'), '');

    // Case 1: Number includes country code (like +93 or 0093)
    if (cleanedNumber.startsWith(countryCode)) {
      // Remove country code part
      cleanedNumber = cleanedNumber.substring(countryCode.length);
    }
    // Case 2: Number might start with international prefix (like 00)
    else if (cleanedNumber.startsWith('00')) {
      // Remove the 00 prefix
      cleanedNumber = cleanedNumber.substring(2);
      // Then check if the rest starts with country code
      if (cleanedNumber.startsWith(countryCode)) {
        cleanedNumber = cleanedNumber.substring(countryCode.length);
      }
    }

    // Check if the remaining number matches the expected length/pattern
    // This is a basic check - you might need to enhance it based on specific country rules
    if (example != null) {
      // Remove any formatting from the example
      final cleanedExample = example.replaceAll(RegExp(r'[^0-9]'), '');

      // Check if the cleaned number has the same length as the example
      if (cleanedNumber.length != cleanedExample.length) {
        return false;
      }

      // You could add more specific pattern checks here if needed
      // For example, check if it starts with certain digits
    }

    return true;
  }

  bool _validateIndonesianNumber(String number, String countryCode) {
    // Remove international prefixes
    if (number.startsWith('+62')) {
      number = number.substring(3);
    } else if (number.startsWith('0062')) {
      number = number.substring(4);
    } else if (number.startsWith('62')) {
      number = number.substring(2);
    }

    if (number.startsWith('0')) {
      number = number.substring(1);
    }

    if (RegExp(r'^[89]').hasMatch(number)) {
      return number.length >= 9 && number.length <= 11;
    } else {
      return number.length >= 7 && number.length <= 10;
    }
  }

  bool isValidPhoneNumber(String countryCode, String phoneNumber) {
    final Map<String, dynamic> country = countryCodes.firstWhere(
      (c) => c["iso2_cc"] == countryCode,
      orElse: () => <String, dynamic>{},
    );

    if (!country.containsKey("example")) return false;

    String example = country["example"] ?? "";
    if (example.isEmpty) return false;
    if (countryCode == 'ID') {
      return _validateIndonesianNumber(phoneNumber, countryCode);
    }

    String pattern = r'^(?:' +
        country["e164_cc"] +
        r')?' +
        example.replaceAll(RegExp(r'\d'), '\\d') +
        r'$';
    RegExp regex = RegExp(pattern);

    return regex.hasMatch(phoneNumber);
  }

  bool isRtlLanguage(String text) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  }

  void navigatorToUserChat({
    required BuildContext context,
    required UserEntity userEntity,
  }) {
    Navigator.pushNamed(
      context,
      Routes.messages,
      arguments: MessagesParameter(
        name: userEntity.name.toString(),
        image: userEntity.profile?.image ?? "",
        userId: userEntity.id.toString(),
        hasColorName: userEntity.hasColorName ?? false,
      ),
    );
  }

  void isFriends({
    required UserEntity userEntity,
    required BuildContext context,
  }) {
    if (userEntity.isFriend!) {
      navigatorToUserChat(context: context, userEntity: userEntity);
    } else {
      showToast(
        context,
        message: StringManager.youAreNotFriends.tr(),
        isError: true,
      );
    }
  }

  bool isSvgaFile(String filePath) {
    return filePath.toLowerCase().contains('.svga') ||
        filePath.toLowerCase().contains('.zz') ||
        filePath.toLowerCase().contains('.zzz');
  }

  String getAppLanguage(BuildContext context) {
    Locale locale = Localizations.localeOf(context);
    return locale.languageCode;
  }

  WabblesModel? getUserWabble(int id) {
    if (id == -1 ||
        HiveManager().getData(
              KeysManager.WABBLES_BOX,
              KeysManager.WABBLES_KEY,
            ) ==
            null) {
      return null;
    } else {
      for (final item in jsonDecode(HiveManager().getData(
        KeysManager.WABBLES_BOX,
        KeysManager.WABBLES_KEY,
      ))) {
        final wabble = WabblesModel.fromJson(item);
        if (wabble.id == id) {
          return wabble;
        }
      }
    }
    return null;
  }

  // List<String> getUserAgencyBadge(List<int> types) {
  //   if (types.isEmpty ||
  //       HiveManager().getData(
  //             KeysManager.AGENCY_BADDES_BOX,
  //             KeysManager.AGENCY_BADGES_KEY,
  //           ) ==
  //           null) {
  //     return [];
  //   } else {
  //     final List<String> badges = <String>[];
  //     for (var item in jsonDecode(HiveManager().getData(
  //       KeysManager.AGENCY_BADDES_BOX,
  //       KeysManager.AGENCY_BADGES_KEY,
  //     ))) {
  //       final badge = AgencyBadgeModel.fromJson(item);
  //       if (types.contains(badge.id ?? 0)) {
  //         badges.add(badge.image ?? '');
  //       }
  //     }
  //     return badges;
  //   }
  // }

  String convertNumerals(String input, {bool? toEnglish = false}) {
    const arabicToEnglishDigits = {
      '٠': '0',
      '١': '1',
      '٢': '2',
      '٣': '3',
      '٤': '4',
      '٥': '5',
      '٦': '6',
      '٧': '7',
      '٨': '8',
      '٩': '9'
    };

    const englishToArabicDigits = {
      '0': '٠',
      '1': '١',
      '2': '٢',
      '3': '٣',
      '4': '٤',
      '5': '٥',
      '6': '٦',
      '7': '٧',
      '8': '٨',
      '9': '٩'
    };

    final mapping =
        (toEnglish ?? false) ? arabicToEnglishDigits : englishToArabicDigits;

    return input.split('').map((char) {
      return mapping[char] ?? char;
    }).join('');
  }

  String convertToAbbreviatedString(dynamic input) {
    num? value;

    // Try parsing if it's a String
    if (input is String) {
      value = num.tryParse(input);
    } else if (input is num) {
      value = input;
    }

    // Default to 0 if parsing fails
    value ??= 0;

    const List<Map<String, dynamic>> abbreviations = [
      {'suffix': 'Q', 'value': 1000000000000000},
      {'suffix': 'T', 'value': 1000000000000},
      {'suffix': 'B', 'value': 1000000000},
      {'suffix': 'M', 'value': 1000000},
      {'suffix': 'K', 'value': 1000},
    ];

    String truncateToDecimalPlaces(num number, int decimalPlaces) {
      final factor = math.pow(10, decimalPlaces);
      final truncated = (number * factor).truncateToDouble() / factor;
      String result = truncated.toStringAsFixed(decimalPlaces);
      return result.contains('.')
          ? result.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '')
          : result;
    }

    for (final abbreviation in abbreviations) {
      final suffix = abbreviation['suffix'];
      final threshold = abbreviation['value'];

      if (value >= threshold) {
        final shortenedValue = value / threshold;
        final decimalPlaces = shortenedValue % 1 == 0 ? 0 : 2;
        final formatted =
            truncateToDecimalPlaces(shortenedValue, decimalPlaces);
        return formatted + suffix;
      }
    }

    return truncateToDecimalPlaces(value, 2);
  }

  int convertFromAbbreviatedString(String value) {
    const Map<String, int> abbreviations = {
      'Q': 1000000000000000, // Quadrillion
      'T': 1000000000000, // Trillion
      'B': 1000000000, // Billion
      'M': 1000000, // Million
      'K': 1000, // Thousand
    };

    final RegExp regex = RegExp(r'^(\d+\.?\d*)([QTBMK]?)$');
    final match = regex.firstMatch(value);

    if (match != null) {
      double number = double.parse(match.group(1)!);
      String suffix = match.group(2)!;

      return (number * (abbreviations[suffix] ?? 1)).toInt();
    }

    return 0; // Return null for invalid inputs
  }

  String getTimeDifference(String dateString) {
    try {
      final DateFormat format = DateFormat("yyyy-MM-dd HH:mm:ss");
      final DateTime inputDate = format.parseUtc(dateString);
      final DateTime now = DateTime.now().toUtc();

      final Duration difference = inputDate.difference(now);

      if (difference.isNegative) {
        return "0m"; // already passed
      }

      final int months = difference.inDays ~/ 30; // rough month calculation
      final int days = difference.inDays % 30;
      final int hours = difference.inHours % 24;
      final int minutes = difference.inMinutes % 60;

      List<String> parts = [];
      if (months > 0) parts.add("${months}m");
      if (days > 0) parts.add("${days}d");
      if (hours > 0) parts.add("${hours}h");
      if (minutes > 0) parts.add("${minutes}m");

      return parts.join(" ");
    } catch (e) {
      return "";
    }
  }

  String timeDifference(String dateString) {
    if (dateString == '') {
      return '';
    }
    // Parse the provided date string
    final DateTime inputDate = DateTime.parse(dateString);

    // Get the current date and time
    final DateTime now = DateTime.now();

    // Calculate the difference between the current time and the provided date
    final Duration difference = now.difference(inputDate);

    // Calculate years, months, and weeks

    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime visitDay =
        DateTime(inputDate.year, inputDate.month, inputDate.day);
    final int daysDiff = today.difference(visitDay).inDays;

    if (daysDiff == 0) {
      if (difference.inHours > 0) {
        return '${difference.inHours} hour(s) ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minute(s) ago';
      } else {
        return '${difference.inSeconds} second(s) ago';
      }
    } else if (daysDiff == 1) {
      return 'Yesterday';
    } else {
      return '${inputDate.year}-${inputDate.month}-${inputDate.day}';
    }
  }

  Future<File> getImageFileFromNetwork(String imageUrl) async {
    var response = await Dio()
        .get(imageUrl, options: Options(responseType: ResponseType.bytes));
    final dir = await getTemporaryDirectory();
    var filename = '${dir.path}/image.png';

    final file = File(filename);
    await file.writeAsBytes(response.data);
    return file;
  }

  static bool getOnBoarding() {
    final hive = HiveManager();
    return hive.getData<bool>(
            KeysManager.USER_BOX, KeysManager.IS_SKIPPED_ONBOARDING_KEY) ??
        false;
  }

  static Future<void> saveOnBoarding() async {
    final hive = HiveManager();

    await hive.saveData<bool>(
        KeysManager.USER_BOX, KeysManager.IS_SKIPPED_ONBOARDING_KEY, true);
  }

  static Future<void> saveLanguageScreen() async {
    final hive = HiveManager();

    await hive.saveData<bool>(
        KeysManager.USER_BOX, KeysManager.IS_SKIPPED_LANGUAGE_KEY, true);
  }

  static bool getLanguageScreen() {
    final hive = HiveManager();
    return hive.getData<bool>(
            KeysManager.USER_BOX, KeysManager.IS_SKIPPED_LANGUAGE_KEY) ??
        false;
  }

  String formatDuration(String? durationString) {
    if (durationString == null || durationString.isEmpty) {
      return '';
    }

    List<String> parts = durationString.split(':');

    // Handle cases where the format is "H:MM:SS.SSSSSS"
    int minutes, seconds;

    if (parts.length == 3) {
      // If hours exist, ignore them and use minutes/seconds
      minutes = int.tryParse(parts[1]) ?? 0;
      seconds = int.tryParse(parts[2].split('.')[0]) ?? 0;
    } else if (parts.length == 2) {
      // If only minutes and seconds exist
      minutes = int.tryParse(parts[0]) ?? 0;
      seconds = int.tryParse(parts[1].split('.')[0]) ?? 0;
    } else {
      return '00:00';
    }

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String formatDurationFromDouble(double seconds) {
    Duration duration = Duration(seconds: seconds.toInt());
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String secs = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$secs";
  }

  static Future<void> openUrl(String urlLink) async {
    final Uri url = Uri.parse(urlLink);
    if (!await launchUrl(url)) {
      throw 'Error launching $url';
    }
  }

  Future<Size?> getImageSize(String path) async {
    final file = File(path);
    if (!await file.exists()) return null;

    final completer = Completer<Size>();
    final image = FileImage(file);
    final stream = image.resolve(const ImageConfiguration());

    late ImageStreamListener listener;
    listener = ImageStreamListener((ImageInfo info, bool _) {
      final myImage = info.image;
      final size = Size(myImage.width.toDouble(), myImage.height.toDouble());
      completer.complete(size);
      stream.removeListener(listener);
    }, onError: (dynamic _, __) {
      stream.removeListener(listener);
    });

    stream.addListener(listener);
    return completer.future;
  }

  static Future<String> detectDevicePlatform() async {
    if (Platform.isIOS) {
      return StringManager.ios;
    }

    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      final manufacturer = androidInfo.manufacturer.toLowerCase();

      if (manufacturer.contains('huawei')) {
        return StringManager.huawei;
      } else {
        return StringManager.android;
      }
    }

    return StringManager.android;
  }

  static Color? safeHexColor(String? hexColor) {
    if (hexColor == null || !hexColor.startsWith('#') || hexColor.length != 7) {
      return null;
    }

    try {
      return Color(int.parse(hexColor.replaceFirst('#', '0xff')));
    } catch (_) {
      return null;
    }
  }

  static String? getCurrentRouteName() {
    final navigatorState = navKey.currentState;

    if (navigatorState == null) return null;

    String? currentRoute;

    navigatorState.popUntil((route) {
      currentRoute = route.settings.name;
      return true;
    });

    return currentRoute;
  }

  Future<void> whatsAppLink(BuildContext context, String url) async {
    if (Platform.isAndroid) {
      final intent = AndroidIntent(
        action: 'action_view',
        data: url,
        flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
      );

      try {
        await intent.launch();
      } catch (e) {
        showDialog(
          context: context,
          builder: (_) => AnimatedDialog(
            title: StringManager.warning,
            titleDivider: false,
            isHideConfirm: true,
            isUpdateDialog: true,
            child: Column(
              children: [
                5.hBox,
                const TextWidget(
                  StringManager.whatsAppNotInstalled,
                ),
              ],
            ),
          ),
        );
      }
    } else {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        log("Cannot launch WhatsAppS");
      }
    }
  }

  String generateRandomFileName({String extension = ''}) {
    final random = math.Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomPart = random.nextInt(1000000); // random number up to 6 digits
    return "file_${timestamp}_$randomPart$extension";
  }

  Future<String> signInAnonymously() async {
    try {
      final params = await FirebaseAuth.instance.signInAnonymously();

      return params.user?.uid ?? '';
    } catch (e, s) {
      Methods.printLog('Error during anonymous sign-in: $e');
      Methods.printLog('Stack trace: $s');
      return '';
    }
  }

  static Future<void> safeSubscribeToTopic() async {
    const String topic = "system_notifications_topic";
    try {
      await FirebaseMessaging.instance.subscribeToTopic(topic);
      Methods.printLog('✅ Subscribed to $topic');
    } catch (e) {
      if (e.toString().contains('SERVICE_NOT_AVAILABLE')) {
        Methods.printLog('⚠️ Network issue, will retry later');
        Future.delayed(
            const Duration(seconds: 10), () => safeSubscribeToTopic());
      } else {
        Methods.printLog('❌ Subscription error: $e');
      }
    }
  }

  static Future<String> getLocalPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }
}
