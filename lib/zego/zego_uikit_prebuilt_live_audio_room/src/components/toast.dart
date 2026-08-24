// Dart imports:
import 'dart:core';

import 'package:general/src/core/index.dart';

typedef ContextQuery = BuildContext Function();

/// @nodoc
class ZegoLiveAudioRoomToast {
  factory ZegoLiveAudioRoomToast() => instance;

  ZegoLiveAudioRoomToast._internal();
  ContextQuery? contextQuery;
  static final ZegoLiveAudioRoomToast instance =
      ZegoLiveAudioRoomToast._internal();

  TextStyle get textStyle => const TextStyle(
        fontSize: 14,
        color: Colors.white,
        fontWeight: FontWeight.w500,
      );

  // ignore: use_setters_to_change_properties
  void init({required ContextQuery contextQuery}) {
    this.contextQuery = contextQuery;
  }

  void show(String message, {bool? isError}) {
    Methods.showToast(
      contextQuery?.call()?? navKey.currentContext!,
      message: message,
      isError: isError ?? false,
    );
  }
}

// ignore: no-empty-block
void showToast(String message) {}

void showDebugToast(String message) {
  if (kDebugMode) {
    ZegoLiveAudioRoomToast.instance.show(message);
  }
}

void showSuccess(String message) {
  ZegoLiveAudioRoomToast.instance
      .show(message, isError: false);
}

void showError(String message) {
  ZegoLiveAudioRoomToast.instance
      .show(message, isError: true);
}