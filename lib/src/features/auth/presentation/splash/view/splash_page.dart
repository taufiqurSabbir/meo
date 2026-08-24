import 'dart:async';
import 'dart:io';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/utils/pip_manager.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/auth/presentation/splash/config_app/config_app_bloc.dart';
import 'package:ipapi/ipapi.dart';
import 'package:ipapi/models/geo_data.dart';
import 'package:video_player/video_player.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  VideoPlayerController? _videoController;
  Timer? _videoTimer;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    PiPManager.safelyDisposePiP();

    if (Platform.isAndroid) {
      ConstantsManager.devicePlatform = StringManager.android;
    } else if (Platform.isIOS) {
      ConstantsManager.devicePlatform = StringManager.ios;
    }

    di<ConfigAppBloc>().add(
      ConfigAppEvent(
        devicePLATFORM: ConstantsManager.devicePlatform,
        versionApp: StringManager.versionApp.toString(),
      ),
    );

    // if (ConstantsManager.isPopLiveApp) {
    //   final token = HiveManager.instance.getData<String>(
    //     KeysManager.USER_BOX,
    //     KeysManager.TOKEN_KEY,
    //   );
    //   if (token != null) di<BannerBloc>().add(const GetBannerEvent());
    //   _initVideo();
    // } else {
    context.read<SplashBloc>().add(const SplashNavigationEvent());
    // }

    _initLocation();
  }

  Future<void> _initLocation() async {
    GeoData? geoData;
    geoData = await IpApi.getData();

    ConstantsManager.updateLocation(
      latitude: geoData?.lat ?? 0.0,
      longitude: geoData?.lon ?? 0.0,
      isoCode: geoData?.countryCode ?? "unknown",
    );
  }

  Future<void> _initVideo() async {
    try {
      _videoController =
          VideoPlayerController.asset(AssetsManager.zionSplashVideo);

      await _videoController?.initialize().whenComplete(() {
        FlutterNativeSplash.remove();
      });

      await _videoController!.play();
      _videoController!.setLooping(false);

      // Get video duration for timer backup
      final videoDuration = _videoController?.value.duration;

      // Start backup timer with video duration + small buffer
      _videoTimer = Timer(
          (videoDuration ?? const Duration()) +
              const Duration(milliseconds: 500), () {
        if (!_hasNavigated) {
          _hasNavigated = true;
          context.read<SplashBloc>().add(const SplashNavigationEvent());
        }
      });

      _videoController!.addListener(() {
        final position = _videoController?.value.position ?? Duration.zero;
        final duration = _videoController?.value.duration ?? Duration.zero;

        if (position >= duration &&
            duration != Duration.zero &&
            !_hasNavigated) {
          _hasNavigated = true;
          _videoTimer?.cancel(); // Cancel timer since video completed normally
          context.read<SplashBloc>().add(const SplashNavigationEvent());
        }
      });

      setState(() {});
    } catch (e, _) {
      if (!_hasNavigated) {
        _hasNavigated = true;
        _videoTimer?.cancel();
        context.read<SplashBloc>().add(const SplashNavigationEvent());
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _videoTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SplashBloc, SplashState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: ConstantsManager.isPopLiveApp
              ? const Color(0xFFf13492)
              : ColorManager.white,
          body: SizedBox(
            width: MediaQuery.sizeOf(context).width,
            height: MediaQuery.sizeOf(context).height,
            child: ConstantsManager.isPopLiveApp
                ? Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: ScreenUtil().screenWidth,
                          color: const Color(0xFFf13492),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Image.asset(
                          AssetsManager.firstPart,
                          width: ScreenUtil().screenWidth,
                          fit: BoxFit.contain,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: ScreenUtil().screenWidth,
                          color: const Color(0xFFf13492),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Image.asset(
                          AssetsManager.secondPart,
                          width: ScreenUtil().screenWidth,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ) /* (_videoController?.value.isInitialized ?? false)
                    ? FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: _videoController?.value.size.width ?? 0.0,
                          height: _videoController?.value.size.height ?? 0.0,
                          child: VideoPlayer(_videoController!),
                        ),
                      )
                    : const Center(child: LoadingView()) */
                : Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      100.hBox,
                      Image.asset(
                        AssetsManager.logo,
                        height: 150.h,
                        width: 150.w,
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
