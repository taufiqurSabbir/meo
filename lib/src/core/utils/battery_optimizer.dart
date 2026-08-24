import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';
import 'package:zego_express_engine/zego_express_engine.dart';

class BatteryOptimizer with WidgetsBindingObserver {
  static final BatteryOptimizer _instance = BatteryOptimizer._internal();
  factory BatteryOptimizer() => _instance;
  BatteryOptimizer._internal();

  bool _isInBackground = false;

  /// Initialize - call once at app start
  Future<void> initialize() async {
    try {
      WidgetsBinding.instance.addObserver(this);

      ZegoController().setVideoConfig();

      Methods.printLog(
          'Battery optimizer initialized - Video: 720p@15fps 800kbps');
    } catch (e) {
      Methods.printLog('Error: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        _handleBackground();
        break;
      case AppLifecycleState.resumed:
        _handleForeground();
        break;
      default:
        break;
    }
  }

  void _handleBackground() async {
    _isInBackground = true;
    try {
      // [NEW]
      if (RoomData.instance.inRoom == true && MainController.isHost) {
        if (!MainController.mutedAudioUsers.value
            .contains(MyDataModel.getInstance().id ?? 0)) {
          MainController.mutedAudioUsers.value
              .add(MyDataModel.getInstance().id ?? 0);
        }
        if (!MainController.mutedVideoUsers.value
            .contains(MyDataModel.getInstance().id ?? 0)) {
          MainController.mutedVideoUsers.value
              .add(MyDataModel.getInstance().id ?? 0);
        }

        ZegoExpressEngine.instance.enableCamera(false);
        ZegoExpressEngine.instance.muteMicrophone(true);
        MainController().sendRTM(
          map: {
            "action": "call_state",
            "state": "call_started",
          },
        );
      }
      di<GiftBloc>().add(const ShowBannerEvent(show: false));
      di<GiftBloc>().add(
        const ShowGiftsEvent(
          isShowGift: false,
          pathGift: '',
          giftType: ShowGiftType.svga,
        ),
      );
      di<AlphaGiftManagerBloc>().add(const EndAlphaGift());
      GiftController().userBannerData.clear();
      GiftController().normalGiftsToShow.clear();

      Methods.printLog('Background mode - 360p video applied');
    } catch (e) {
      Methods.printLog('Background error: $e');
    }
  }

  void _handleForeground() async {
    _isInBackground = false;
    try {
      // [NEW]
      if (RoomData.instance.inRoom == true && MainController.isHost) {
        MainController.mutedAudioUsers.notifyListeners();
        MainController.mutedVideoUsers.notifyListeners();
        MainController().sendRTM(
          map: {
            "action": "call_state",
            "state": "call_ended",
          },
        );
      }
      if (RoomHeader.isShareDialogOpen == true) {
        RoomHeader.isShareDialogOpen = false;
      }

      Methods.printLog('Foreground mode - 720p video restored');
    } catch (e) {
      Methods.printLog('Foreground error: $e');
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Methods.printLog('Battery optimizer disposed');
  }

  bool get isInBackground => _isInBackground;
}
