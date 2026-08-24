// Dart imports:
import 'dart:io' show Platform;

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Project imports:
import 'package:general/zego/zego_uikit/src/channel/platform_interface.dart';
import 'package:general/zego/zego_uikit/src/services/services.dart';

/// @nodoc
/// An implementation of [ZegoUIKitPluginPlatform] that uses method channels.
class MethodChannelZegoUIKitPlugin extends ZegoUIKitPluginPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('zego_uikit_plugin');

  /// backToDesktop
  @override
  Future<void> backToDesktop({
    bool nonRoot = false,
  }) async {
    if (Platform.isIOS) {
      ZegoLoggerService.logInfo(
        'not support in iOS',
        tag: 'uikit-channel',
        subTag: 'backToDesktop',
      );
      return;
    }

    ZegoLoggerService.logInfo(
      'nonRoot:$nonRoot',
      tag: 'uikit-channel',
      subTag: 'backToDesktop',
    );

    try {
      await methodChannel.invokeMethod<String>('backToDesktop', {
        'nonRoot': nonRoot,
      });
    } on PlatformException catch (e) {
      ZegoLoggerService.logError(
        'Failed to back to desktop: $e.',
        tag: 'uikit-channel',
        subTag: 'backToDesktop',
      );
    }
  }

  @override
  Future<bool> isLockScreen() async {
    if (Platform.isIOS) {
      ZegoLoggerService.logInfo(
        'not support in iOS',
        tag: 'uikit-channel',
        subTag: 'isLockScreen',
      );
      return false;
    }

    var isLock = false;
    try {
      isLock = await methodChannel.invokeMethod<bool?>('isLockScreen') ?? false;
    } on PlatformException catch (e) {
      ZegoLoggerService.logError(
        'Failed to check isLock: $e.',
        tag: 'uikit-channel',
        subTag: 'isLockScreen',
      );
    }

    return isLock;
  }

  /// check app running
  /// only support android
  @override
  Future<bool> checkAppRunning() async {
    if (Platform.isIOS) {
      ZegoLoggerService.logInfo(
        'not support in iOS',
        tag: 'uikit-channel',
        subTag: 'channel',
      );

      return false;
    }

    ZegoLoggerService.logInfo(
      'checkAppRunning',
      tag: 'uikit-channel',
      subTag: 'checkAppRunning',
    );

    var isAppRunning = false;
    try {
      isAppRunning =
          await methodChannel.invokeMethod<bool?>('checkAppRunning') ?? false;
    } on PlatformException catch (e) {
      ZegoLoggerService.logError(
        'Failed to check app running: $e.',
        tag: 'uikit-channel',
        subTag: 'checkAppRunning',
      );
    }

    return isAppRunning;
  }

  /// active app to foreground
  /// only support android
  @override
  Future<void> activeAppToForeground() async {
    if (Platform.isIOS) {
      ZegoLoggerService.logInfo(
        'not support in iOS',
        tag: 'uikit-channel',
        subTag: 'activeAppToForeground',
      );

      return;
    }

    ZegoLoggerService.logInfo(
      'activeAppToForeground',
      tag: 'uikit-channel',
      subTag: 'activeAppToForeground',
    );

    try {
      await methodChannel.invokeMethod('activeAppToForeground', {});
    } on PlatformException catch (e) {
      ZegoLoggerService.logError(
        'Failed to active app to foreground: $e.',
        tag: 'uikit-channel',
        subTag: 'activeAppToForeground',
      );
    }
  }

  /// request dismiss keyguard
  /// only support android
  @override
  Future<void> requestDismissKeyguard() async {
    if (Platform.isIOS) {
      ZegoLoggerService.logInfo(
        'not support in iOS',
        tag: 'uikit-channel',
        subTag: 'requestDismissKeyguard',
      );

      return;
    }

    ZegoLoggerService.logInfo(
      'requestDismissKeyguard',
      tag: 'uikit-channel',
      subTag: 'requestDismissKeyguard',
    );

    try {
      await methodChannel.invokeMethod('requestDismissKeyguard', {});
    } on PlatformException catch (e) {
      ZegoLoggerService.logError(
        'Failed to request dismiss keyguard: $e.',
        tag: 'uikit-channel',
        subTag: 'requestDismissKeyguard',
      );
    }
  }
}
