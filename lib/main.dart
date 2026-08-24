import 'dart:async';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:general/firebase_options.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/services/notification/notification_service.dart';
import 'package:general/src/core/utils/pip_manager.dart';
import 'package:general/src/features/room_live/compnents/beauty_effects/beauty_filter_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
final NavObserver navigatorObserver = NavObserver();

ValueNotifier<bool> isInPip = ValueNotifier(false);
bool isAuthenticated = true;

Future<void> main() async {
  runZonedGuarded<Future<void>>(() async {
    WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

    try {
      Methods.printLog("⏳ Starting initialization...");
      // ✅ Initialize Firebase only once
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      Methods.printLog("✅ Firebase initialized");

      // ✅ Setup Crashlytics
      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterFatalError;

      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
      Methods.printLog("✅ Crashlytics ready");

      // ✅ Disable Firebase Performance (optional)
      await FirebasePerformance.instance.setPerformanceCollectionEnabled(false);
      await Firebase.initializeApp();

      // ✅ Initialize Dependency Injection
      await DependencyInjectionService.init();
      Methods.printLog("✅ Dependency Injection complete");

      // ✅ Localization setup
      await EasyLocalization.ensureInitialized();
      Methods.printLog("✅ EasyLocalization initialized");

      // ✅ Initialize Hive and open required boxes
      await Hive.initFlutter();
      Methods.printLog("✅ Hive init");

      await BeautyFilterPreferences.init();

      await Future.wait([
        HiveManager().openBox(KeysManager.USER_BOX),
        HiveManager().openBox(KeysManager.FRAMES_BOX),
        HiveManager().openBox(KeysManager.AGENCY_BADDES_BOX),
        HiveManager().openBox(KeysManager.WABBLES_BOX),
        HiveManager().openBox(KeysManager.BUBBLE_PADDING_BOX),
        HiveManager().openBox(KeysManager.GAMES_BOX),
        HiveManager().openBox(KeysManager.MUSIC_BOX),
        HiveManager().openBox(KeysManager.ROOMS_BOX),
        HiveManager().openBox(KeysManager.ROOM_USERS_BOX),
      ]);
      Methods.printLog("✅ Hive boxes opened");

      // ✅ Notifications setup
      Methods.printLog("🚀 Initializing Notifications...");
      await NotificationService().initialize();
      Methods.printLog("✅ Notifications initialized");

      FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
      Methods.printLog("✅ Firebase Messaging background handler set");

      // ✅ Request notification permission if needed
      if (await Permission.notification.isDenied) {
        Methods.printLog("⚠️ Notification permission denied, requesting...");
        await Permission.notification.request();
      } else {
        Methods.printLog("✅ Notification permission already granted");
      }

    //  // ✅ Request microphone permission if needed
    //   if (await Permission.microphone.isDenied) {
    //     Methods.printLog("⚠️ Microphone permission denied, requesting...");
    //     await Permission.microphone.request();
    //   } else {
    //     Methods.printLog("✅ Microphone permission already granted");
    //   }

      // ✅ Lock orientation to portrait
      Methods.printLog("📱 Locking orientation...");
      await SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp],
      );
      Methods.printLog("✅ Orientation locked");

      // ✅ Start PiP listener
      PiPManager.pipListener();
      Methods.printLog("🎯 PiP listener started");

      if (Platform.isIOS) {
        EndPoints.iosPath = await Methods.getLocalPath();
      }
    } catch (error, stack) {
      Methods.printLog("❌ Initialization failed: $error");
      Methods.printLog("StackTrace: $stack");
      await FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }

    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.toString().contains('Invalid state transition')) {
        // Log but don't crash
        Methods.printLog('Suppressed lifecycle error: ${details.summary}');
        return;
      }
      FlutterError.presentError(details);
    };

    // ✅ Run the app safely after initialization
    runApp(
      EasyLocalization(
        path: 'lib/core/translations/',
        fallbackLocale: Locale(LanguageType.en.name),
        saveLocale: true,
        assetLoader: const LocaleKeys(),
        startLocale: Locale(LanguageType.en.name),
        supportedLocales: [
          Locale(LanguageType.ar.name),
          Locale(LanguageType.en.name),
          Locale(LanguageType.tr.name),
          Locale(LanguageType.ur.name),
          Locale(LanguageType.hi.name),
        ],
        child: Builder(
          builder: (context) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: MediaQuery.textScalerOf(context).clamp(
                  minScaleFactor: 1.0,
                  maxScaleFactor: 1.0,
                ),
              ),
              child: TempApp(),
            );
          },
        ),
      ),
    );
  }, (error, stack) {
    Methods.printLog("❌ Uncaught Zone Error: $error");
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  });
}
