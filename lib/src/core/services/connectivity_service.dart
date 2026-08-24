import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/music/bloc/music_bloc.dart';
import 'package:general/src/features/room/room.dart';

class ConnectivityService {
  // Singleton instance
  ConnectivityService._internal();
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;

  late final Connectivity _connectivity = Connectivity();

  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  Stream<bool> get connectionStream => _connectionController.stream;

  bool isConnected = true;

  Future<void> init() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _updateConnectionStatus(result);
    } on PlatformException {
      _updateConnectionStatus([ConnectivityResult.none]);
    }

    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  void _updateConnectionStatus(List<ConnectivityResult> result) {
    isConnected = !result.contains(ConnectivityResult.none);
    _connectionController.add(isConnected);
    HomePage.isConnectToInternet = isConnected;
    final isPlaying = ZegoUIKit.instance.getMediaPlayStateNotifier().value ==
        ZegoUIKitMediaPlayState.playing;
    if (isPlaying && isConnected) {
      di<MusicAudioBloc>().add(const PauseMusicEvent());
    }
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    if (!_connectionController.isClosed) {
      _connectionController.close();
    }
  }
}
