import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/services/connectivity_service.dart';
import 'package:general/src/features/home/presentation/banner/view/alert_banner_body.dart';
import 'package:general/src/features/room/presentation/component/games/banners/normal_games_banner.dart';
import 'package:general/src/features/room/presentation/component/games/banners/zion_games_banner.dart';
import 'package:general/src/features/room/presentation/gifts/view/component/gift_banners/lucky_gift_banner.dart';
import 'package:general/src/features/room/presentation/gifts/view/component/gift_banners/lucky_gift_banner_for_waka.dart';
import 'package:general/src/features/room/presentation/lucky_box/widgets/show_lucky_banner_widget.dart';
import 'package:general/src/features/room/presentation/minimize/minimize_widget.dart';
import 'package:general/src/features/room/presentation/super_bomb/view/widgets/super_boom_banner.dart';
import 'package:general/src/features/room/presentation/yallow_banner/controller/controller.dart';
import 'package:general/src/features/room/presentation/yallow_banner/view/yallow_banner_widget.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/minimize/minimize_for_live.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:zego_express_engine/zego_express_engine.dart';
import 'widgets/on_multiable_tab.dart';

class TempApp extends StatefulWidget {
  const TempApp._internal();

  static const TempApp _instance = TempApp._internal();

  factory TempApp() => _instance;

  @override
  State<TempApp> createState() => _TempAppState();
}

class _TempAppState extends State<TempApp> {
  final ConnectivityService _connectivityService = ConnectivityService();

  @override
  void initState() {
    super.initState();
    _connectivityService.init();
  }

  @override
  void dispose() {
    _connectivityService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(395, 850),
      minTextAdapt: true,
      splitScreenMode: true,
      ensureScreenSize: true,
      useInheritedMediaQuery: true,
      enableScaleText: () => true,
      builder: (context, _) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: ConstantsManager.isTempoApp
            ? const SystemUiOverlayStyle(
                statusBarColor: ColorManager.redIndicator,
                statusBarBrightness: Brightness.light,
                statusBarIconBrightness: Brightness.light,
                systemNavigationBarColor: ColorManager.black,
                //
                systemNavigationBarDividerColor: ColorManager.transparent,
                systemNavigationBarIconBrightness: Brightness.light,
                systemStatusBarContrastEnforced: false,
                systemNavigationBarContrastEnforced: false,
              )
            : const SystemUiOverlayStyle(
                statusBarColor: ColorManager.transparent,
                statusBarBrightness: Brightness.dark,
                statusBarIconBrightness: Brightness.dark,
                //
                systemNavigationBarDividerColor: ColorManager.transparent,
                systemNavigationBarIconBrightness: Brightness.light,
                systemStatusBarContrastEnforced: false,
                systemNavigationBarContrastEnforced: false,
              ),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: navKey,
          navigatorObservers: [navigatorObserver],
          localizationsDelegates: context.localizationDelegates
            ..addAll([...PhoneFieldLocalization.delegates]),
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          theme: LightTheme.theme,
          themeMode: ThemeMode.light,
          initialRoute: Routes.splash,
          routes: Routes.routes,
          scrollBehavior:
              const MaterialScrollBehavior().copyWith(overscroll: false),
          builder: (_, child) => Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => _MainLayout(child: child),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MainLayout extends StatelessWidget {
  final Widget? child;

  const _MainLayout({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorManager.transparent,
      child: SafeArea(
        top: ConstantsManager.isTempoApp,
        bottom: !Platform.isIOS,
        child: StreamBuilder<bool>(
            stream: ConnectivityService().connectionStream,
            builder: (context, snapshot) {
              final isConnected = snapshot.data ?? true;
              Methods.printLog("is_connected: $isConnected");
              Methods.printLog("is_connected: ${HomePage.isConnectToInternet}");
              return Stack(
                fit: StackFit.expand,
                children: [
                  Column(
                    children: [
                      if (ConstantsManager.isTempoApp) const AlertBannerBody(),
                      Expanded(child: _StackWithOutBanner(child: child)),
                    ],
                  ),
                  if (!isConnected) const _NoConnectionBody(),
                ],
              );
            }),
      ),
    );
  }
}

class _StackWithOutBanner extends StatelessWidget {
  final Widget? child;

  const _StackWithOutBanner({this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child ?? const SizedBox.shrink(),
        //! Normal Gift Banner
        BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
          bloc: di<FetchUserDataBloc>(),
          builder: (_, state) {
            final data = state.bannerData?["gift"];
            if (data != null &&
                data.isNotEmpty &&
                state.bannerData?['bannerType'] == 'normal' &&
                !isInPip.value) {
              return PositionedDirectional(
                start: 20.w,
                end: 20.w,
                top: 45.h,
                child: MultiTapCard(
                  onTap: () => _giftTap(data),
                  child: GiftBannerWidgetNew(
                    giftPrice: data['num_gift'].toString(),
                    sendDataUser: RoomVisitorModel(image: data['s_image']),
                    receiverDataUser: RoomVisitorModel(image: data['r_image']),
                    giftImage: data['gift_img'] ?? '',
                    isPassword: data['is_password'] ?? false,
                    speed: data['speed'] ?? "normal",
                  ),
                ),
              );
            } else {
              return const SizedBox();
            }
          },
        ),
        //! Lucky Gift Banner
        BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
          bloc: di<FetchUserDataBloc>(),
          builder: (_, state) {
            final data = state.bannerData;
            if (data != null &&
                data.isNotEmpty &&
                data['bannerType'] == 'lucky') {
              return BlocBuilder<LayoutBloc, LayoutState>(
                bloc: di<LayoutBloc>(),
                builder: (context, state) {
                  final isShouldShow = state.currentIndex != 1 &&
                      state.currentIndex != 2 &&
                      navigatorObserver.currentRoute != Routes.coinsPage &&
                      navigatorObserver.currentRoute != Routes.languageScreen &&
                      navigatorObserver.currentRoute.toString() != "/";
                  return isShouldShow
                      ? Positioned(
                          top: 45.h,
                          left: 0.w,
                          right: 0.w,
                          child: ConstantsManager.isWakaChatApp
                              ? MultiTapCard(
                                  onTap: () => _giftTap(data),
                                  child: LuckyGiftBannerForWaka(data: data),
                                )
                              : MultiTapCard(
                                  onTap: () => _giftTap(data),
                                  child: LuckyGiftBanner(data: data),
                                ),
                        )
                      : const SizedBox();
                },
              );
            }
            return const SizedBox();
          },
        ),
        //! Game Banner
        BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
          bloc: di<FetchUserDataBloc>(),
          builder: (_, state) {
            final data = state.bannerData;
            if (data != null &&
                data.isNotEmpty &&
                data['bannerType'] == 'game') {
              return BlocBuilder<LayoutBloc, LayoutState>(
                bloc: di<LayoutBloc>(),
                builder: (context, state) {
                  final isShouldShow = state.currentIndex != 1 &&
                      state.currentIndex != 2 &&
                      navigatorObserver.currentRoute != Routes.coinsPage &&
                      navigatorObserver.currentRoute != Routes.languageScreen &&
                      navigatorObserver.currentRoute.toString() != "/";
                  return isShouldShow
                      ? Positioned(
                          top: 20.h,
                          left: 0.w,
                          right: 0.w,
                          child: ConstantsManager.isPopLiveApp
                              ? ZionGamesBanner(
                                  username: data["uName"] ?? "",
                                  coins: data["coins"] ?? "",
                                  userImage: data["uImage"] ?? "",
                                  gameImage: data["gImage"] ?? "",
                                  speed: data["speed"] ?? "normal",
                                )
                              : NormalGamesBanner(
                                  username: data["uName"] ?? "",
                                  coins: data["coins"] ?? "",
                                  userImage: data["uImage"] ?? "",
                                  gameImage: data["gImage"] ?? "",
                                  speed: data["speed"] ?? "normal",
                                ),
                        )
                      : const SizedBox();
                },
              );
            }
            return const SizedBox();
          },
        ),
        //! Special Banner
        BlocBuilder<LayoutBloc, LayoutState>(
          bloc: di<LayoutBloc>(),
          builder: (context, state) {
            return ValueListenableBuilder<bool>(
              valueListenable: YallowBannerController().isShowYallowBanner,
              builder: (context, isShow, _) {
                final shouldShow = state.currentIndex != 1 &&
                    state.currentIndex != 2 &&
                    navigatorObserver.currentRoute != Routes.coinsPage &&
                    navigatorObserver.currentRoute != Routes.languageScreen &&
                    navigatorObserver.currentRoute.toString() != "/";
                return isShow && shouldShow
                    ? Padding(
                        padding: EdgeInsets.only(
                          top: 30.h,
                          right: 30.w,
                        ),
                        child: ShowYallowBannerWidget(
                          senderYallowBanner:
                              YallowBannerController().senderData,
                        ),
                      )
                    : const SizedBox();
              },
            );
          },
        ),
        //! Lucky Banner
        BlocBuilder<LayoutBloc, LayoutState>(
          bloc: di<LayoutBloc>(),
          builder: (context, state) {
            return ValueListenableBuilder(
              valueListenable: LuckyBoxVariables.activeBannersNotifier,
              builder: (_, __, ___) {
                final shouldShow = state.currentIndex != 1 &&
                    state.currentIndex != 2 &&
                    navigatorObserver.currentRoute != Routes.coinsPage &&
                    navigatorObserver.currentRoute != Routes.languageScreen &&
                    navigatorObserver.currentRoute.toString() != "/" &&
                    !isInPip.value;
                final banners = LuckyBoxVariables.activeBanners;
                const double bannerHeight = 80.0;
                const double spacing = 20.0;
                const double startTop = 180.0;
                if (!shouldShow) {
                  LuckyBoxVariables.activeBanners.clear();
                }
                return shouldShow
                    ? Stack(
                        children: [
                          for (final banner in banners)
                            if (LuckyBoxVariables.bannerIndexMap
                                .containsKey('${banner['ownerBoxUId']}'))
                              AnimatedPositionedDirectional(
                                key: ValueKey('${banner['ownerBoxUId']}'),
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                top: startTop +
                                    LuckyBoxVariables.bannerIndexMap[
                                            '${banner['ownerBoxUId']}']! *
                                        (bannerHeight + spacing),
                                start: 0,
                                end: 0,
                                child: ShowLuckyBannerWidget(
                                  bannerLuckyBoxModel: banner,
                                ),
                              )
                        ],
                      )
                    : const SizedBox();
              },
            );
          },
        ),
        //!  Boom Banner
        BlocBuilder<LayoutBloc, LayoutState>(
          bloc: di<LayoutBloc>(),
          builder: (context, state) {
            return ValueListenableBuilder<Map<String, dynamic>?>(
              valueListenable: SuperBoomController.currentBomb,
              builder: (context, bomb, _) {
                final shouldShow = state.currentIndex != 1 &&
                    state.currentIndex != 2 &&
                    navigatorObserver.currentRoute != Routes.coinsPage &&
                    navigatorObserver.currentRoute != Routes.languageScreen &&
                    navigatorObserver.currentRoute.toString() != "/" &&
                    !isInPip.value;

                return bomb == null || !shouldShow
                    ? const SizedBox()
                    : Positioned(
                        top: 100.0,
                        child: MultiTapCard(
                          onTap: () => _giftTap(bomb),
                          child: SuperBoomBanner(bomb: bomb),
                        ),
                      );
              },
            );
          },
        ),
        ValueListenableBuilder<String>(
          valueListenable: MainController.streamType,
          builder: (context, type, _) {
            return type == "audio"
                ? const MinimizeWidget()
                : const MinimizeLiveWidget();
          },
        ),
      ],
    );
  }

  void _giftTap(Map<String, dynamic> data) async {
    if (ConstantsManager.isOptionalUpdate == true) {
      if (di<HomeBloc>().state.currentIndex == 2) {
        ZegoExpressEngine.instance
            .logoutRoom(MyDataModel.getInstance().id!.toString());
      }
      final roomId = int.parse(data['room_id'].toString());
      final ownerId = data['room_owner_id'];
      final isPassword = data['is_password'] ?? false;

      final context = navKey.currentContext!;

      if (RoomData.instance.inRoom &&
          roomId.toString() == RoomData.instance.room.id.toString()) {
      } else {
        await showDialog(
          context: context,
          builder: (ctx) => AnimatedDialog(
            title: '${StringManager.enterRoom2.tr()} ?',
            description: StringManager.areYouSureEnterRoom.tr(),
            onTapCancel: () {
              Navigator.of(context).pop();
            },
            onTap: () {
              if (LayoutPage.isKeepInRoom.value != true &&
                  RoomData.instance.inRoom) {
                Navigator.pop(context);
              }
              Navigator.pop(context);

              Methods().checkIfRoomHasPassword(
                context: context,
                isLive: data["room_type"].toString() == "live",
                roomData: RoomEntity(
                  id: roomId,
                  passwordStatus: isPassword,
                  giftPrice: data['gift_price'].toString(),
                  ownerId: ownerId,
                  name: data['room_name'],
                  cover: data['room_cover'],
                  roomBackground: data['room_background'],
                  mode: data['room_mode'].toString(),
                  uuidOwnerRoom: data['room_uuid'].toString(),
                ),
              );

              LayoutPage.isKeepInRoom.value = false;
            },
          ),
        );
      }
    }
  }
}

class _NoConnectionBody extends StatelessWidget {
  const _NoConnectionBody();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: const Color(0x73000000),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 500.w,
            ),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: 15.radius),
              margin: context.paddingSymmetric(horizontal: 25, vertical: 20),
              child: Padding(
                padding: context.paddingAll(15),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    10.verticalSpace,
                    Icon(
                      CupertinoIcons.wifi_slash,
                      size: 60.h,
                      color: ColorManager.red,
                    ),
                    20.verticalSpace,
                    Text(
                      "No Internet Connection",
                      textAlign: TextAlign.center,
                      style: context.bodyLarge.w600,
                    ),
                    5.verticalSpace,
                    Text(
                      "Please check your internet connection and try again",
                      textAlign: TextAlign.center,
                      style: context.bodyLarge.copyWith(
                        fontSize: 15.sp,
                        color: ColorManager.black.withOpacity(0.4),
                      ),
                    ),
                    30.verticalSpace,
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: ColorManager.red.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: ColorManager.red,
                            size: 20.w,
                          ),
                          10.horizontalSpace,
                          Expanded(
                            child: Text(
                              "This alert will be dismissed automatically when connection is restored",
                              style: context.bodyMedium.copyWith(
                                fontSize: 14,
                                color: ColorManager.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    10.hBox,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NavObserver extends NavigatorObserver {
  String? currentRoute;
  bool isDialogShowing = false;

  @override
  void didPush(Route route, Route? previousRoute) {
    currentRoute = route.settings.name;
    if (route is PopupRoute) isDialogShowing = true;
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    currentRoute = previousRoute?.settings.name;
    if (route is PopupRoute) isDialogShowing = false;
    super.didPop(route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    currentRoute = newRoute?.settings.name;
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}
