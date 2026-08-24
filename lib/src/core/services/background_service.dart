import 'package:general/src/core/index.dart';

class BackgroundServiceManager {
  BackgroundServiceManager._internal();

  static final BackgroundServiceManager _instance =
      BackgroundServiceManager._internal();

  factory BackgroundServiceManager() => _instance;

  final MethodChannel _platform = const MethodChannel('background_service');

  /// Starts the background service with a localized notification.
  Future<void> startService() async {
    try {
      await _platform.invokeMethod(
        'startService',
        {
          "notification-title": null,
          "notification-des": null,
        },
      );
    } on PlatformException catch (e) {
      Methods.printLog(
        "[BackgroundServiceManager] Failed to start service → ${e.message}",
      );
    }
  }

  /// Hides the ongoing foreground notification.
  Future<void> stopForegroundNotification() async {
    try {
      await _platform.invokeMethod('hideNotification');
    } on PlatformException catch (e) {
      Methods.printLog(
        "[BackgroundServiceManager] Failed to stop foreground notification → ${e.message}",
      );
    }
  }

  /// Stops the background service completely.
  Future<void> stopService() async {
    try {
      await _platform.invokeMethod('stopService');
    } on PlatformException catch (e) {
      Methods.printLog(
        "[BackgroundServiceManager] Failed to stop service → ${e.message}",
      );
    }
  }
}
