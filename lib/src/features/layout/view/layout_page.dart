import 'dart:convert';
import 'dart:io';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:general/src/core/services/dynamic_link_handler.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/core/widgets/update_dialog.dart';
import 'package:general/src/features/agency/data/model/host_requests_model.dart';
import 'package:general/src/features/agency/presentation/charge_agency/view/component/host_withdrawel_screen/bloc/get_setting_manager/get_setting_bloc.dart';
import 'package:general/src/features/agency/presentation/charge_agency/view/component/host_withdrawel_screen/bloc/host_requests_manager/host_requests_bloc.dart';
import 'package:general/src/features/auth/presentation/splash/config_app/config_app_bloc.dart';
import 'package:general/src/features/chats/chats.dart';
import 'package:general/src/features/games/presentation/games/view/games_page.dart';
import 'package:general/src/features/moment/presentation/bloc/moment_bloc/moment_bloc.dart';
import 'package:general/src/features/moment/presentation/bloc/moment_bloc/moment_event.dart';
import 'package:general/src/features/profile/presentation/coins/bloc/my_store_bloc/my_store_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_event.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/view/main_reels_screen.dart';
import 'package:general/src/features/room/presentation/component/widgets/pip_widget.dart';
import 'package:general/src/features/room/presentation/manager/fetch_zego_credentials_bloc/fetch_zego_credentials_bloc.dart';
import 'package:general/src/features/room/presentation/manager/fetch_zego_credentials_bloc/fetch_zego_credentials_event.dart';
import 'package:general/src/features/room/presentation/manager/fetch_zego_credentials_bloc/fetch_zego_credentials_state.dart';
import 'package:general/src/features/room/presentation/manager/get_room_credentials_bloc/get_room_credentials_bloc.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';

class LayoutPage extends StatefulWidget {
  const LayoutPage({super.key});

  @override
  State<LayoutPage> createState() => _LayoutPageState();

  static ValueNotifier<bool> isKeepInRoom = ValueNotifier<bool>(false);
}

class _LayoutPageState extends State<LayoutPage> {
  bool _isDialogVisible = false;

  @override
  void initState() {
    if (Platform.isAndroid) {
      ConstantsManager.devicePlatform = StringManager.android;
    } else if (Platform.isIOS) {
      ConstantsManager.devicePlatform = StringManager.ios;
    }
    di<GetRoomCredentialsBloc>().add(GetRoomCredentialsEvent());

    if (!di<ConfigAppBloc>().state.requestState.isLoaded) {
      di<ConfigAppBloc>().add(
        ConfigAppEvent(
          devicePLATFORM: ConstantsManager.devicePlatform,
          versionApp: StringManager.versionApp.toString(),
        ),
      );
    } else {
      // If ConfigAppBloc is already loaded, check for update dialog
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final configState = di<ConfigAppBloc>().state;

        if (configState.requestState.isLoaded &&
            configState.config?.isLastVersion != true) {
          showDialog(
            context: context,
            barrierDismissible: true,
            barrierColor: Colors.black.withOpacity(0.5), // <-- IMPORTANT

            builder: (_) => PopScope(
              canPop: true,
              onPopInvoked: (_) {}, // block back press

              child: ForceUpdateDialog(
                description: StringManager.updatDesc.tr(),
                isOptionalUpdate: true,
                onConfirm: () {
                  Methods.openUrl(ConstantsManager.appURL);
                },
              ),
            ),
          );
        }
      });
    }

    if (!di<FetchUserDataBloc>().state.reqState.isLoaded) {
      di<FetchUserDataBloc>().add(
        const FetchMyDataEvent(isLoading: false, initPusher: true),
      );
    }

    if (di<FetchZegoCredentialsBloc>().state is! FetchZegoCredentialsSucsses) {
      di<FetchZegoCredentialsBloc>().add(FetchZegoCredentialsEvent());
    }

    if (!di<MyStoreBloc>().state.reqState.isLoaded) {
      di<MyStoreBloc>().add(const GetMyStoreEvent(isLoading: false));
    }

    if (!di<GetSettingBloc>().state.state.isLoaded) {
      di<GetSettingBloc>().add(const GetSettingsEvent());
    }

    Methods.safeSubscribeToTopic();
    super.initState();
  }

  Future<bool> _onWillPop() async {
    final layoutBloc = di<LayoutBloc>();
    if (layoutBloc.state.currentIndex != 0) {
      layoutBloc.add(const ChangeIndexEvent(currentIdex: 0));
      return false;
    } else {
      final shouldClose = await showDialog<bool>(
        context: context,
        builder: (context) => AnimatedDialog(
          title: StringManager.note.tr(),
          description: StringManager.areYouSureExit.tr(),
          onTap: () {
            if (RoomData.instance.inRoom == true) {
              Methods().exitFromRoom(
                RoomData.instance.room.ownerId.toString(),
                RoomData.instance.room.id ?? 0,
                context,
                callback: () {
                  Navigator.of(context).pop(true);
                },
              );
            } else {
              Navigator.of(context).pop(true);
            }
          },
        ),
      );
      return shouldClose ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final normalPage =
        BlocListener<GetRoomCredentialsBloc, GetRoomCredentialsState>(
      bloc: di<GetRoomCredentialsBloc>(),
      listener: (context, state) {
        if (state.requestState.isLoaded) {
          MainController.type = state.entity?.library ?? "";
          MainController.isAutoPreview = state.entity?.isAutoPreview ?? true;
          ConstantsManager.hasFilter = state.entity?.zego.hasFilter ?? false;
          ZegoController.appID = int.parse(state.entity?.zego.appId ?? "");
          ZegoController.appSign = state.entity?.zego.appSign ?? "";
          ZegoController.liveType = state.entity?.zego.liveType ?? "";
        }
      },
      child: BlocListener<ConfigAppBloc, ConfigAppState>(
        bloc: di<ConfigAppBloc>(),
        listener: (context, state) {
          if (state.requestState.isLoaded) {
            state.config?.isLastVersion != true
                ? showDialog(
                    context: context,
                    barrierDismissible: true,
                    barrierColor:
                        Colors.black.withOpacity(0.5), // <-- IMPORTANT

                    builder: (_) => PopScope(
                      canPop: true,
                      onPopInvoked: (_) {}, // block back press

                      child: ForceUpdateDialog(
                        description: StringManager.updatDesc.tr(),
                        isOptionalUpdate: true,
                        onConfirm: () {
                          Methods.openUrl(ConstantsManager.appURL);
                        },
                      ),
                    ),
                  )
                : const SizedBox();
          }
        },
        child:
            BlocListener<FetchZegoCredentialsBloc, FetchZegoCredentialsState>(
          bloc: di<FetchZegoCredentialsBloc>(),
          listener: (context, state) {
            if (state is FetchZegoCredentialsSucsses) {
              const String keyString = "7b5d61e6f4a8c2d3e9b7a6f8e1c3d2f4";
              final key = encrypt.Key.fromUtf8(keyString);
              final iv = encrypt.IV.fromUtf8(keyString.substring(0, 16));

              final encrypter = encrypt.Encrypter(
                encrypt.AES(key, mode: encrypt.AESMode.cbc),
              );
              final decrypted = encrypter.decrypt64(state.data, iv: iv);

              Map<String, dynamic> data = jsonDecode(decrypted);

              appID = data["zego_app_id"];
              appSign = data["app_sign"];

              youtubeApiKey = data["youtube_key"] ??
                  "AIzaSyBMoMeZTBcuFPU97UK1L0nlf4bN4KxJkWo";

              Future.delayed(
                const Duration(seconds: 2),
                () => DynamicLinkHandler.instance.initialize(),
              );
            }
          },
          child: BlocListener<HostRequestsBloc, HostRequestsState>(
            bloc: di<HostRequestsBloc>(),
            listener: (context, state) {
              if (state.getListStatus.isLoaded) {
                if ((state.hostRequestsModel ?? []).isNotEmpty &&
                    !_isDialogVisible) {
                  _isDialogVisible = true;
                  _showHostRequestDialog(
                    state.hostRequestsModel![0],
                    context,
                  );
                }
              }
              if (state.makeActionStatus.isLoaded) {
                Methods.showToast(context, message: state.message ?? '');
              } else if (state.makeActionStatus.isError) {
                Methods.showToast(
                  context,
                  message: state.message ?? '',
                  isError: true,
                );
              }
            },
            child: BlocBuilder<LayoutBloc, LayoutState>(
              bloc: di<LayoutBloc>(),
              builder: (context, state) {
                return PopScope(
                  canPop: false,
                  onPopInvokedWithResult: (didPop, result) async {
                    if (didPop) return;
                    bool isShouldPop = await _onWillPop();
                    if (isShouldPop) {
                      SystemNavigator.pop();
                    }
                  },
                  child: Scaffold(
                    body: Stack(
                      children: [
                        IndexedStack(
                          index: state.currentIndex,
                          children: state.pages,
                        ),
                        if (state.currentIndex == 1 &&
                            ConstantsManager.isReelsVisible)
                          const ReelsScreen(),
                        if (state.currentIndex == 1 &&
                            !ConstantsManager.isReelsVisible)
                          const GamesPage(),
                      ],
                    ),
                    bottomNavigationBar: Container(
                      height: 70.h,
                      width: ScreenUtil().screenWidth,
                      decoration: BoxDecoration(
                        gradient: state.currentIndex == 1 &&
                                ConstantsManager.isReelsVisible
                            ? null
                            : GradientHelper.buildGradientFromBottomColor(
                                ColorManager.bottomNavColor,
                              ),
                        border: const Border(
                          top: BorderSide(
                            width: 0.2,
                            color: ColorManager.grey,
                          ),
                        ),
                      ),
                      child: _BottomNavigationBar(
                        index: state.currentIndex,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    if (Platform.isAndroid) {
      return PipWidget(normalPage: normalPage);
    } else {
      return normalPage;
    }
  }

  Future<void> _showHostRequestDialog(
    HostRequestsModel data,
    BuildContext context,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AnimatedDialog(
          title: StringManager.hostRequest.tr(),
          onTap: () {
            di<HostRequestsBloc>().add(
              HostRequestActionEvent(
                id: data.id!.toString(),
                answer: "confirm",
              ),
            );
            Navigator.pop(context);
          },
          billText: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: "${StringManager.paymentMethod.tr()}: ",
                  style: context.bodyMedium.w300,
                ),
                TextSpan(
                  text: data.paymentGateway ?? "",
                  style: context.bodyMedium.w300.colorExt(ColorManager.primary),
                ),
                TextSpan(
                  text: "  ${StringManager.usd.tr()}: ",
                  style: context.bodyMedium.w300,
                ),
                TextSpan(
                  text: (data.usd ?? 0).toString(),
                  style: context.bodyMedium.w300.colorExt(ColorManager.primary),
                ),
                TextSpan(
                  text: '   ${StringManager.hostRequestHint.tr()}',
                  style: context.bodyMedium.w300,
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          child: InkWell(
            onTap: () {
              InteractiveViewer(
                child: ImageViewWidget(
                  url: EndPoints.getImage(data.billImage ?? ''),
                  boxFit: BoxFit.contain,
                  width: double.infinity,
                ),
              );
            },
            child: ImageViewWidget(
              url: data.billImage ?? '',
              radius: 12.r,
              height: ScreenUtil().screenHeight * 0.15,
              width: ScreenUtil().screenWidth * 0.5,
            ),
          ),
        );
      },
    );
  }
}

class _BottomNavigationBar extends StatelessWidget {
  const _BottomNavigationBar({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      items: [
        BottomNavigationBarItem(
          icon: !ConstantsManager.isSvgaNavBar
              ? Image.asset(
                  AssetsManager.icon1,
                  height: 28.5.h,
                  width: 28.5.w,
                  color: ColorManager.bottomNavInactiveColor,
                )
              : Image.asset(
                  AssetsManager.homeIcon,
                  height: 32.5.h,
                  width: 32.5.w,
                  color: ColorManager.bottomNavInactiveColor,
                ),
          activeIcon: !ConstantsManager.isSvgaNavBar
              ? Image.asset(
                  AssetsManager.icon1,
                  height: 28.5.h,
                  width: 28.5.w,
                  color: ColorManager.bottomNavActiveColor,
                )
              : ShowSVGA(
                  svgaAssetPath: AssetsManager.homeIconActive,
                  isNeedToRepeat: false,
                  height: 35.h,
                  width: 35.w,
                ),
          label: StringManager.home.tr(),
        ),
        BottomNavigationBarItem(
          icon: !ConstantsManager.isSvgaNavBar
              ? Image.asset(
                  ConstantsManager.isReelsVisible
                      ? AssetsManager.icon2
                      : AssetsManager.icon2_1,
                  height: 28.5.h,
                  width: 28.5.w,
                  color: ColorManager.bottomNavInactiveColor,
                )
              : Image.asset(
                  ConstantsManager.isReelsVisible
                      ? AssetsManager.liveIconUnActive
                      : AssetsManager.gamesIconUnActive,
                  height: 30.h,
                  width: 30.w,
                  color: ColorManager.bottomNavInactiveColor,
                ),
          activeIcon: !ConstantsManager.isSvgaNavBar
              ? Image.asset(
                  ConstantsManager.isReelsVisible
                      ? AssetsManager.icon2
                      : AssetsManager.icon2_1,
                  height: 28.5.h,
                  width: 28.5.w,
                  color: ColorManager.bottomNavActiveColor,
                )
              : ShowSVGA(
                  svgaAssetPath: ConstantsManager.isReelsVisible
                      ? AssetsManager.liveIconActive
                      : AssetsManager.gamesIconActive,
                  isNeedToRepeat: false,
                  height: 30.h,
                  width: 30.w,
                ),
          label: ConstantsManager.isReelsVisible
              ? StringManager.reels.tr()
              : StringManager.games.tr(),
        ),
        BottomNavigationBarItem(
          icon: !ConstantsManager.isSvgaNavBar
              ? Image.asset(
                  AssetsManager.icon4,
                  height: 28.5.h,
                  width: 28.5.w,
                  color: ColorManager.bottomNavInactiveColor,
                )
              : Image.asset(
                  AssetsManager.profileMessageIcon,
                  height: 30.h,
                  width: 30.w,
                  color: ColorManager.bottomNavInactiveColor,
                ),
          activeIcon: !ConstantsManager.isSvgaNavBar
              ? Image.asset(
                  AssetsManager.icon4,
                  height: 28.5.h,
                  width: 28.5.w,
                  color: ColorManager.bottomNavActiveColor,
                )
              : ShowSVGA(
                  svgaAssetPath: AssetsManager.chatIconActive,
                  isNeedToRepeat: false,
                  height: 35.h,
                  width: 35.w,
                ),
          label: StringManager.chat.tr(),
        ),
        BottomNavigationBarItem(
          icon: !ConstantsManager.isSvgaNavBar
              ? Image.asset(
                  AssetsManager.icon3,
                  height: 28.5.h,
                  width: 28.5.w,
                  color: ColorManager.bottomNavInactiveColor,
                )
              : Image.asset(
                  AssetsManager.momentIcon,
                  height: 30.h,
                  width: 30.w,
                  color: ColorManager.bottomNavInactiveColor,
                ),
          activeIcon: !ConstantsManager.isSvgaNavBar
              ? Image.asset(
                  AssetsManager.icon3,
                  height: 28.5.h,
                  width: 28.5.w,
                  color: ColorManager.bottomNavActiveColor,
                )
              : ShowSVGA(
                  svgaAssetPath: AssetsManager.momentIconActive,
                  isNeedToRepeat: false,
                  height: 30.h,
                  width: 30.w,
                ),
          label: StringManager.moment.tr(),
        ),
        BottomNavigationBarItem(
          icon: !ConstantsManager.isSvgaNavBar
              ? Image.asset(
                  AssetsManager.icon5,
                  height: 28.5.h,
                  width: 28.5.w,
                  color: ColorManager.bottomNavInactiveColor,
                )
              : Image.asset(
                  AssetsManager.profileIcon,
                  height: 30.h,
                  width: 30.w,
                  color: ColorManager.bottomNavInactiveColor,
                ),
          activeIcon: !ConstantsManager.isSvgaNavBar
              ? Image.asset(
                  AssetsManager.icon5,
                  height: 28.5.h,
                  width: 28.5.w,
                  color: ColorManager.bottomNavActiveColor,
                )
              : ShowSVGA(
                  svgaAssetPath: AssetsManager.profileIconActive,
                  isNeedToRepeat: false,
                  height: 30.h,
                  width: 30.w,
                ),
          label: StringManager.mine.tr(),
        ),
      ],
      backgroundColor: index == 1 && ConstantsManager.isReelsVisible
          ? ColorManager.black
          : !ConstantsManager.isSvgaNavBar
              ? ColorManager.transparent
              : ColorManager.white,
      currentIndex: index,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        if (index == 2) {
          if (di<FetchUsersChatBloc>().state.reqState.isIdle) {
            di<FetchUsersChatBloc>().add(const GetChatUsersEvent(userId: ''));
          }
          di<FetchUsersChatBloc>()
              .add(const AddChatUsersListenerEvent(userId: ''));
        } else if (index == 3) {
          if (!di<MomentBloc>().state.reqState.isLoaded) {
            di<MomentBloc>().add(const FetchMomentData());
          }
        } else if (index == 4) {
          di<GetUserBadgesBloc>()
              .add(GetUserBadgesData(id: MyDataModel.getInstance().id ?? 0));
        }
        di<LayoutBloc>().add(ChangeIndexEvent(currentIdex: index));
        HomePage.isFirstTime = false;
      },
      elevation: 0,
      selectedLabelStyle: context.bodyMedium
          .size(12)
          .w500
          .colorExt(ColorManager.bottomNavActiveColor),
      showSelectedLabels: true,
      showUnselectedLabels: true,
      selectedItemColor: ColorManager.bottomNavActiveColor,
      unselectedItemColor: index == 1 && ConstantsManager.isReelsVisible
          ? ColorManager.white
          : ColorManager.bottomNavInactiveColor
        ..withValues(alpha: (0.5)),
      unselectedLabelStyle: context.bodyMedium
          .size(12)
          .w500
          .colorExt(ColorManager.bottomNavInactiveColor),
    );
  }

  Future<void> deleteExistingKeys() async {
    final keysToDelete = [
      KeysManager.BACKGROUND_KEY,
      KeysManager.BACKGROUND_TYPE_KEY,
      KeysManager.BOTTOM_NAV_COLOR_KEY,
      KeysManager.ACTIVE_COLOR_KEY,
      KeysManager.INACTIVE_COLOR_KEY,
      KeysManager.HEADER_COLOR_KEY,
      KeysManager.BUTTON_TEXT_COLOR_KEY,
    ];

    for (final key in keysToDelete) {
      await HiveManager.instance.deleteData(KeysManager.USER_BOX, key);
    }
  }
}
