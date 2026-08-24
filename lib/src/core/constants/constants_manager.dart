import 'dart:io';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/utils/pip_manager.dart';
import 'package:general/src/features/room/presentation/room_controller.dart';
import 'package:general/src/features/setting/setting.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/src/core/core_managers.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

class ConstantsManager {
  const ConstantsManager._();

  static bool isTempoApp = false;
  static bool isWakaChatApp = false;
  static bool isPopLiveApp = false;
  static bool isHostAgencyVisible = true;
  static bool isReelsVisible = false;
  static bool isSvgaNavBar = true;
  static String devicePlatform = '';
  static bool isColorUpdated = false;
  static bool hasFilter = false;
  static bool isShowCinemaMode = false;
  static bool isShowLive = true;
  static bool isShowRoomActivity = false;
  static String appURL = '';
  static bool isOptionalUpdate = true;
  // static bool isLuckyGiftV2Enabled = true;

  static final ValueNotifier<String> iso = ValueNotifier('');
  static final ValueNotifier<double> lat = ValueNotifier(0.0);
  static final ValueNotifier<double> long = ValueNotifier(0.0);

  // Optional: helper methods to update them cleanly
  static void updateLocation({
    required double latitude,
    required double longitude,
    required String isoCode,
  }) {
    // Update latitude
    lat.value = latitude;
    lat.notifyListeners();

    // Update longitude
    long.value = longitude;
    long.notifyListeners();

    // Update isoCode
    iso.value = isoCode;
    iso.notifyListeners();
    DioFactory().refreshHeaders();

    Methods.printLog('[LocationInit] ✅ update location completed.');
  }

  static List<String> settingsTitles = [
    StringManager.aboutUs.tr(),
    StringManager.blockList.tr(),
    StringManager.switchAccount.tr(),
    StringManager.privacyPolicy.tr(),
    StringManager.vipPrivilege.tr(),
    StringManager.logOut.tr(),
  ];

  static List<String> accountSettingsTitles = [
    StringManager.whatsapp.tr(),
    StringManager.huawei.tr(),
    StringManager.googleAccount.tr(),
    if (Platform.isIOS) StringManager.appleId.tr(),
  ];
  static List<String> accountSettingIcon = [
    AssetsManager.phone,
    AssetsManager.googleIcon,
    AssetsManager.googleIcon,
    if (Platform.isIOS) AssetsManager.appleIcon,
  ];

  static List<Function()> settingsOnTaps = [
    () {
      navKey.currentContext!.pushNamedRoute(Routes.accountSettingPage);
    },
    () {
      navKey.currentContext!
          .pushNamedRoute(Routes.languageScreen, arguments: false);
    },
    () {
      navKey.currentContext!.pushNamedRoute(Routes.deleteAccountPage);
    }
  ];

  static List<Function()> settingsOnTaps2({BuildContext? context}) => [
        () {
          navKey.currentContext!.pushNamedRoute(Routes.aboutUsPage);
        },
        () {
          navKey.currentContext!.pushNamedRoute(Routes.blockList);
        },
        () {
          navKey.currentContext!.pushNamedRoute(Routes.privacy);
        },
        () {
          navKey.currentContext!.pushNamedRoute(Routes.privacyScreen);
        },
        () {
          showDialog(
            context: context!,
            builder: (_) => AnimatedDialog(
              title: StringManager.logOut.tr(),
              description: StringManager.logOutDescribe.tr(),
              onTap: () {
                if (RoomData.instance.inRoom) {
                  ZegoLiveAudioRoomManagers().uninitPluginAndManagers();

                  ZegoUIKitPrebuiltLiveAudioRoomController()
                      .private
                      .uninitByPrebuilt();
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
                  PiPManager.safelyDisposePiP();
                  Methods().exitFromRoom(
                    RoomData.instance.room.ownerId.toString(),
                    RoomData.instance.room.id!,
                    navKey.currentState!.context,
                  );
                  Future.delayed(const Duration(milliseconds: 300), () {
                    di<LogOutBloc>().add(const LogOutEvent());
                  });
                } else {
                  di<LogOutBloc>().add(const LogOutEvent());
                }
              },
            ),
          );
        },
      ];
}
