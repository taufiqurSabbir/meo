import 'package:general/src/core/index.dart';
import 'package:general/src/core/services/background_service.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/room.dart';

class PiPManager {
  // ----------- Singleton -----------
  PiPManager._internal();
  static final PiPManager _instance = PiPManager._internal();
  factory PiPManager() => _instance;
  // ----------------------------------

  static const platform = MethodChannel('pip_channel');

  static Future<bool> enableAutoPiP(bool enable) async {
    try {
      final result = await platform.invokeMethod('enableAutoPiP', {
        'enable': enable,
      });
      return result == true;
    } catch (e) {
      Methods.printLog("Error setting auto PiP: $e");
      return false;
    }
  }

  static Future<bool> enterPiP({double aspectRatio = 16 / 9}) async {
    try {
      final result = await platform.invokeMethod('enterPiP', {
        'aspectRatio': aspectRatio,
      });
      return result == true;
    } catch (e) {
      Methods.printLog("Error entering PiP: $e");
      return false;
    }
  }

  static Future<bool> exitPiP() async {
    try {
      final result = await platform.invokeMethod('exitPiP');
      return result == true;
    } catch (e) {
      Methods.printLog("Error exiting PiP: $e");
      return false;
    }
  }

  static Future<bool> isPiPActive() async {
    try {
      final result = await platform.invokeMethod('isPiPActive');
      return result == true;
    } catch (e) {
      Methods.printLog("Error checking PiP status: $e");
      return false;
    }
  }

  static Future<bool> isPiPSupported() async {
    try {
      final result = await platform.invokeMethod('isPiPSupported');
      return result == true;
    } catch (e) {
      Methods.printLog("Error checking PiP support: $e");
      return false;
    }
  }

  static void pipListener() {
    const platform = MethodChannel('pip_channel');

    platform.setMethodCallHandler((call) async {
      if (call.method == 'enteredPiP') {
        Methods.printLog("Entered PiP");
        isInPip.value = true;
        LuckyBoxVariables.activeBanners.clear();
        LuckyBoxVariables.bannerQueue.clear();
        LuckyBoxVariables.bannerIndexMap.clear();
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
        if (RoomData.instance.inRoom) {
          if (navigatorObserver.currentRoute == null) {
            Navigator.popUntil(
              navKey.currentContext!,
              (route) => navigatorObserver.currentRoute == Routes.roomScreen,
            );
          }
        }
        await BackgroundServiceManager().startService();
      } else if (call.method == 'exitedPiP') {
        Methods.printLog("Exited PiP");
        isInPip.value = false;
        LuckyBoxVariables.activeBanners.clear();
        LuckyBoxVariables.bannerQueue.clear();
        LuckyBoxVariables.bannerIndexMap.clear();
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
        await BackgroundServiceManager().stopForegroundNotification();
      }
    });
  }

  static void safelyDisposePiP() async {
    try {
      await ZegoUIKitPrebuiltLiveAudioRoomController().pip.cancelBackground();
      ZegoUIKitPrebuiltLiveAudioRoomController().pip.private.uninitByPrebuilt();
    } catch (e, stackTrace) {
      Methods.printLog('Error while disposing PiP: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
