import 'package:general/src/core/index.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MusicController {
  static final ValueNotifier<int> volumePer = ValueNotifier<int>(0);
  static final ValueNotifier<bool> muteVolume = ValueNotifier<bool>(false);
  static const String _volumeKey = 'music_volume';

  static Future<void> cacheVolume(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_volumeKey, value);
  }

  static Future<int> getCachedVolume() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_volumeKey) ?? 50; // Default to 50 if not set
  }

  static String formatTime(int milliseconds) {
    int totalSeconds = milliseconds ~/ 1000;
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;

    String twoDigits(int n) => n.toString().padLeft(2, '0');

    return "${twoDigits(minutes)}:${twoDigits(seconds)}";
  }
}
