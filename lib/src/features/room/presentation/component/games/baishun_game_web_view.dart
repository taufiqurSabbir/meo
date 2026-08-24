import 'dart:developer';
import 'dart:io';
import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/games/presentation/games/bloc/explore/explore_bloc.dart';
import 'package:general/src/features/room/presentation/component/games/game_loading_screen.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:convert';

class BaishunGameWebViewScreen extends StatefulWidget {
  final String token;
  final String userId;
  final String url;
  final String appChannel;
  final String? gameMode;
  final int appId;
  final String? roomId;
  final int gsp;

  const BaishunGameWebViewScreen({
    super.key,
    required this.token,
    required this.userId,
    required this.url,
    required this.appChannel,
    required this.appId,
    required this.gsp,
    this.gameMode,
    this.roomId,
  });

  @override
  State<BaishunGameWebViewScreen> createState() =>
      _BaishunGameWebViewScreenState();
}

class _BaishunGameWebViewScreenState extends State<BaishunGameWebViewScreen> {
  WebViewController controller = WebViewController();
  final EventChannel _eventChannelPlugin = const EventChannel('baishunChannel');

  final ValueNotifier<bool> _isLoading = ValueNotifier(true);

  String _mapLanguageCode(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;

    switch (locale) {
      case 'ar':
        return "7";
      case 'en':
        return "2";
      case 'tr':
        return "10";
      case 'ur':
        return "11";
      case 'hi':
        return "2";
      default:
        return "2";
    }
  }

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(ColorManager.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));

    if (Platform.isAndroid) {
      _eventChannelPlugin.receiveBroadcastStream().listen((event) {
        final obj = json.decode(event);
        String jsFunName = obj['jsCallback'];

        if (jsFunName.contains('getConfig')) {
          final configData = {
            'appChannel': widget.appChannel,
            'appId': widget.appId,
            'userId': widget.userId,
            'code': widget.token,
            'roomId': widget.roomId ?? "",
            'gameMode': widget.gameMode ?? "3",
            'language': _mapLanguageCode(context),
            'gameConfig': {
              'sceneMode': 0,
              'currencyIcon':
                  "https://bobilive-comtest.jieyou.shop/h5web/GameH5/showDemo/game_bean.png"
            },
            'gsp': widget.gsp
          };
          String jsUrl = "$jsFunName(${json.encode(configData)})";
          controller.runJavaScript(jsUrl);
        } else if (jsFunName.contains('destroy')) {
        } else if (jsFunName.contains('gameRecharge')) {
        } else if (jsFunName.contains('gameLoaded')) {
          _isLoading.value = false;
        }
      });
    } else {
      controller.addJavaScriptChannel("getConfig",
          onMessageReceived: (JavaScriptMessage jsonMessage) {
        if (kDebugMode) {
          log("Received message from JS: ${jsonMessage.message}");
        }
        final obj = json.decode(jsonMessage.message);
        String jsFunName = obj['jsCallback'];

        final configData0 = {
          'appChannel': widget.appChannel,
          'appId': widget.appId,
          'userId': widget.userId,
          'code': widget.token,
          'roomId': widget.roomId ?? "",
          'gameMode': widget.gameMode ?? "3",
          'language': _mapLanguageCode(context),
          'gameConfig': {
            'sceneMode': 0,
            'currencyIcon':
                "https://bobilive-comtest.jieyou.shop/h5web/GameH5/showDemo/game_bean.png"
          },
          'gsp': 201
        };
        String jsUrl = "$jsFunName(${json.encode(configData0)})";
        controller.runJavaScript(jsUrl);
      });

      controller.addJavaScriptChannel("destroy",
          onMessageReceived: (JavaScriptMessage message) {});

      controller.addJavaScriptChannel("gameRecharge",
          onMessageReceived: (JavaScriptMessage message) {});

      controller.addJavaScriptChannel("gameLoaded",
          onMessageReceived: (JavaScriptMessage message) {
        _isLoading.value = false;
      });
    }

    WakelockPlus.enable();
  }

  @override
  void dispose() {
    di<ExploreBloc>().add(const StopGameEvent());

    controller.clearCache();
    controller.loadRequest(
      Uri.dataFromString('about:blank'),
    );

    if (Platform.isAndroid) {
      _eventChannelPlugin.receiveBroadcastStream().drain();
    }

    _isLoading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.white,
      body: Stack(
        children: [
          WebViewWidget(controller: controller),

          ValueListenableBuilder<bool>(
            valueListenable: _isLoading,
            builder: (_, loading, __) =>
                loading ? const GameLoadingScreen() : const SizedBox.shrink(),
          )
        ],
      ),
    );
  }
}
