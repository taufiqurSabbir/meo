import 'dart:async';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/presentation/splash/config_app/config_app_bloc.dart';
import '../../../../home/presentation/banner/banner_bloc/banner_bloc.dart';
import '../../../../home/presentation/banner/banner_bloc/banner_event.dart';

part 'splash_event.dart';

part 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc() : super(const SplashInitial()) {
    on<SplashNavigationEvent>(_navigationEvent);
  }

  // Events
  void _navigationEvent(
    SplashNavigationEvent event,
    Emitter<SplashState> emit,
  ) {
    FlutterNativeSplash.remove();
    final token = HiveManager.instance
        .getData<String>(KeysManager.USER_BOX, KeysManager.TOKEN_KEY);
    // if (!ConstantsManager.isPopLiveApp) {
      if (token != null) di<BannerBloc>().add(const GetBannerEvent());
    // }

    Future.delayed(
      const Duration(seconds: /* ConstantsManager.isPopLiveApp ? 0 : */ 3),
      () async {
        final isSkippedOnBoarding = Methods.getOnBoarding();
        final isSkippedLanguage = Methods.getLanguageScreen();
        if (isSkippedLanguage == false) {
          navKey.currentContext?.pushNamedAndRemoveUntil(
            Routes.languageScreen,
            arguments: true,
          );
        } else if (isSkippedOnBoarding == false) {
          navKey.currentContext
              ?.pushNamedAndRemoveUntil(Routes.onBoardingScreen);
        } else {
          token == null
              ? navKey.currentContext?.pushNamedAndRemoveUntil(Routes.intro)
              : di<BannerBloc>().state.bannerEntity != null
                  ? navKey.currentContext
                      ?.pushNamedAndRemoveUntil(Routes.bannerScreen)
                  : navKey.currentContext
                      ?.pushNamedAndRemoveUntil(Routes.layout);
        }
        // if (di<ConfigAppBloc>().state.requestState.isError) {
        //   Navigator.pushNamedAndRemoveUntil(
        //     navKey.currentContext!,
        //     Routes.refreshScreen,
        //     (route) => false,
        //   );
        //   return;
        // }
      },
    );
  }
}
