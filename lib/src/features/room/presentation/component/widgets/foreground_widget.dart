import 'dart:async';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/cache/cache_alpha_widget.dart';
import 'package:general/src/core/widgets/cache/cache_vap_widget.dart';
import 'package:general/src/core/widgets/cache/cache_video_widget.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/home/domain/entities/carousel_entity.dart';
import 'package:general/src/features/home/presentation/home/bloc/get_carousel_manager/get_carousel_bloc.dart';
import 'package:general/src/features/home/presentation/home/view/components/carousel_page_view.dart';
import 'package:general/src/features/pusher/data/data_source/pusher_presence.dart';
import 'package:general/src/features/room/presentation/component/pk/counter_time_pk_widget.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/gift_bloc/gift_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/view/component/gift_banners/lucky_gift_win.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_state.dart';
import 'package:general/src/features/room/presentation/gifts/view/widgets/show_normal_gift.dart';
import 'package:general/src/features/room/presentation/lucky_box/widgets/lucky_box_icon.dart';
import 'package:general/src/features/room/presentation/manager/alpha_gift_manager/alpha_gift_manager_bloc.dart';
import 'package:general/src/features/room/presentation/manager/alpha_gift_manager/alpha_gift_manager_state.dart';
import 'package:general/src/features/room/presentation/manager/clear_mode_manager/clear_mode_bloc.dart';
import 'package:general/src/features/room/presentation/manager/clear_mode_manager/clear_mode_state.dart';
import 'package:general/src/features/room/presentation/manager/kickout_manger/kickout_bloc.dart';
import 'package:general/src/features/room/presentation/manager/kickout_manger/kickout_states.dart';
import 'package:general/src/features/room/presentation/music/view/component/music_widget.dart';
import 'package:general/src/features/room/presentation/super_bomb/view/widgets/super_bomb_widget.dart';
import 'package:general/src/features/room/presentation/youtube/youtube_controller.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

class ForegroundWidget extends StatefulWidget {
  final VoidCallback? giftButtonCallBack;

  const ForegroundWidget({
    super.key,
    this.giftButtonCallBack,
  });

  static ValueNotifier<bool> isKick = ValueNotifier<bool>(false);
  static ValueNotifier<bool> openGames = ValueNotifier<bool>(false);

  @override
  State<ForegroundWidget> createState() => _ForegroundWidgetState();
}

class _ForegroundWidgetState extends State<ForegroundWidget>
    with TickerProviderStateMixin {
  EnterRoomSuccesMessageState? _cachedRoomState;
  late final ValueNotifier<ZegoUIKitRoomState> _roomStateStream;
  bool _isAlreadyHandledMismatch = false;

  @override
  void initState() {
    super.initState();
    _roomStateStream = ZegoUIKit.instance.getRoomStateStream();
    _roomStateStream.addListener(_handleRoomStateChange);
  }

  void _handleRoomStateChange() {
    Methods.printLog(
      'Room state changed: ${_roomStateStream.value.reason}',
    );
    final roomState = _roomStateStream.value;

    if (_cachedRoomState != null &&
        roomState.reason == ZegoRoomStateChangedReason.Logined &&
        !_isAlreadyHandledMismatch) {
      final expectedRoomId = _cachedRoomState?.room.id.toString();
      final currentRoomId = ZegoUIKit.instance.getRoom().id;

      if (currentRoomId != expectedRoomId) {
        _isAlreadyHandledMismatch = true;

        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await Methods().exitFromRoom(
            RoomData.instance.room.ownerId.toString(),
            RoomData.instance.room.id ?? -1,
            navKey.currentState!.context,
            callback: () async {
              Navigator.pop(context);

              await Future.delayed(const Duration(milliseconds: 300));

              showDialog(
                context: navKey.currentState!.context,
                builder: (_) {
                  return AnimatedDialog(
                    title: StringManager.unExpectedError.tr(),
                    description: "Opps! Something went wrong",
                    needPopScope: true,
                    conText: StringManager.exit.tr(),
                    isHideConfirm: false,
                    isUpdateDialog: false,
                    onTap: () {
                      Navigator.pop(navKey.currentState!.context);
                    },
                  );
                },
              );
            },
          );
        });
      } else {
        _isAlreadyHandledMismatch = true;
        onEnterRoomSuccess();
      }
      _roomStateStream.removeListener(_handleRoomStateChange);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RoomHandlerBloc, RoomHandlerStates>(
      bloc: di<RoomHandlerBloc>(),
      listener: (context, state) async {
        if (state is EnterRoomSuccesMessageState) {
          if (MainController.streamType.value == 'audio') {
            _cachedRoomState = null;
            _cachedRoomState = state;
            _isAlreadyHandledMismatch = false;
            _handleRoomStateChange();
          } else {
            if (!MainController.isHost) {
              int attempts = 0;
              void checkHostPresence() {
                attempts++;
                bool hostMissing = (state.room.isLive == false &&
                        !MainController.usersInRoom.value
                            .contains(state.room.ownerId)) ||
                    !MainController.usersInRoom.value
                        .contains(state.room.ownerId);
                if (hostMissing) {
                  if (attempts < 2) {
                    Future.delayed(
                        const Duration(seconds: 2), checkHostPresence);
                  } else {
                    Methods().exitFromRoom(
                      RoomData.instance.room.ownerId.toString(),
                      RoomData.instance.room.id ?? -1,
                      context,
                    );
                    Navigator.pushReplacementNamed(
                      context,
                      Routes.endedLiveScreen,
                      arguments: RoomEntity(
                        name: state.room.roomName,
                        cover: state.room.roomCover,
                        roomBackground: state.room.roomCover,
                      ),
                    );
                  }
                }
              }

              Future.delayed(const Duration(seconds: 1), checkHostPresence);
            }
          }

          PusherService().initPusher(
            RoomData.instance.pusherCredential,
            RoomData.instance.room.id ?? 0,
          );

          RoomBackground.imgBackground.value = state.room.roomBackground ?? "";
          if (state.room.mode.toString() != '5') {
            YouTubeController.isCinemaMode.value = false;
          }
          if (state.room.mode.toString() == '2') {
            RoomData.instance.kLayoutMode = LayoutMode.seats12;
          } else if (state.room.mode.toString() == '1') {
            RoomData.instance.kLayoutMode = LayoutMode.seats16;
          } else if (state.room.mode.toString() == "5") {
            YouTubeController.isCinemaMode.value = true;
            RoomData.instance.kLayoutMode = LayoutMode.cinemaMode;
          } else if (state.room.mode.toString() == "8") {
            RoomData.instance.kLayoutMode = LayoutMode.seats8;
          } else {
            RoomData.instance.kLayoutMode = LayoutMode.seats9;
          }
          di<GiftBloc>()
              .add(UpdateRoomGiftsPriceEvent(price: '${state.room.giftPrice}'));
          Methods.setDataRooms(
            data: {
              "name": state.room.roomName ?? "",
              "ownerId": state.room.ownerId,
              "id": state.room.id,
              "cover": state.room.roomCover,
              "roomIntro": state.room.roomIntro,
              "roomRule": state.room.roomRule,
              "background": state.room.roomBackground,
              "mode": state.room.mode,
              "uuid": state.room.uuidOwnerRoom,
              "giftPrice": state.room.giftPrice,
              "ownerSpecialId": state.room.ownerSpecialId,
              'ownerIdColors': state.room.ownerImageColor?.color
            },
            id: state.room.id.toString(),
          );

          LockRoomDialog.roomIsLoked = state.room.roomPassStatus ?? false;
          setState(() {
            RoomData.instance.room = state.room;
          });

          for (String element in (RoomData.instance.room.admins ?? [])) {
            RoomData.instance.adminsInRoom.putIfAbsent(element, () => element);
          }
          if (RoomData.instance.room.showPk == 1) {
            showPK(this);
            Methods.printLog(
              "showPK called with room data: ${RoomData.instance.room.showPk}",
            );
          }
          if (RoomData.instance.room.isPK == 1) {
            PkController.isPK.value = true;
            PkController.showPK.value = true;
            PkController.timeMinutePK =
                RoomData.instance.room.pkModel?.timeMPk ?? 0;
            PkController.timeSecondPK =
                RoomData.instance.room.pkModel?.timeSPk ?? 0;
            PkController.scoreTeam1 =
                RoomData.instance.room.pkModel?.team1Score ?? 0;
            PkController.scoreTeam2 =
                RoomData.instance.room.pkModel?.team2Score ?? 0;
            PkController.precantgeTeam1 =
                RoomData.instance.room.pkModel?.percentageTeam1?.toDouble() ??
                    0;
            PkController.precantgeTeam2 =
                RoomData.instance.room.pkModel?.percentageTeam2?.toDouble() ??
                    0;
            PKWidget.pkId =
                RoomData.instance.room.pkModel?.pkId.toString() ?? '';
            PKWidget.isStartPK.value = true;
            PkController.updatePKNotifier.value =
                PkController.updatePKNotifier.value + 1;

            di<SetTimerPK>().start(
              context,
              RoomData.instance.room.ownerId.toString(),
              RoomData.instance.room.id.toString(),
            );
          }

          MainController.roomRules.value = state.room.roomRule;
          MainController.roomRules.notifyListeners();
        } else if (state is EnterRoomErrorMessageState) {
          RoomData.instance.inRoom = false;

          if (state.errorMessage
              .toString()
              .contains("The room is locked please enter the password")) {
            context.popRoute();
            Methods().checkIfRoomHasPassword(
              context: navKey.currentState!.context,
              roomData: RoomEntity(
                name: RoomData.instance.room.roomName,
                ownerId: RoomData.instance.room.ownerId,
                id: RoomData.instance.room.id,
                roomBackground: RoomData.instance.room.roomCover,
                passwordStatus: true,
                mode: RoomData.instance.room.mode,
                uuidOwnerRoom: RoomData.instance.room.uuidOwnerRoom,
              ),
            );
          } else {
            await Methods().exitFromRoom(
              RoomData.instance.room.ownerId.toString(),
              RoomData.instance.room.id!,
              navKey.currentState!.context,
              callback: () async {
                Navigator.pop(context);
                LayoutPage.isKeepInRoom.value = true;
                LayoutPage.isKeepInRoom.value = false;

                await Future.delayed(const Duration(milliseconds: 300));

                showDialog(
                  context: navKey.currentState!.context,
                  builder: (_) {
                    return AnimatedDialog(
                      title: StringManager.unExpectedError.tr(),
                      description: state.errorMessage,
                      needPopScope: true,
                      conText: StringManager.exit.tr(),
                      isHideConfirm: false,
                      isUpdateDialog: false,
                      onTap: () {
                        Navigator.pop(navKey.currentState!.context);
                      },
                    );
                  },
                );
              },
            );
          }
        }
      },
      child: BlocListener<KickoutBloc, KickoutStates>(
        bloc: di<KickoutBloc>(),
        listener: (context, state) {
          if (state is SuccessKickoutState) {
            Methods.showToast(context, message: state.successMessage);
          } else if (state is ErrorKickoutState) {
            Methods.showToast(context,
                message: state.errorMessage, isError: true);
          } else if (state is LoadingKickoutState) {
            Methods.showToast(context, isLoading: true);
          }
        },
        child: BlocListener<PrivacyBloc, PrivacyState>(
          bloc: di<PrivacyBloc>(),
          listener: (context, state) {
            if (state is SuccessState) {
              Methods.showToast(context, message: state.massege);
            } else if (state is ErrorState) {
              Methods.showToast(context, message: state.massege, isError: true);
            } else if (state is LoadingState) {
              Methods.showToast(context, isLoading: true);
            }
          },
          child: BlocListener<ClearModeBloc, ClearModeState>(
            bloc: di<ClearModeBloc>(),
            listener: (context, state) {
              if (state is ClearModeLoadingState) {
                Methods.showToast(context, isLoading: true);
              } else if (state is ClearModeSuccessState) {
                Methods.showToast(context, message: StringManager.success.tr());
                di<FetchUserDataBloc>()
                    .add(const FetchMyDataEvent(isLoading: false));
              } else if (state is ClearModeErrorState) {
                Methods.showToast(context,
                    message: state.message, isError: true);
              }
            },
            child: BlocListener<OnRoomBloc, OnRoomStates>(
              bloc: di<OnRoomBloc>(),
              listener: (context, state) async {
                if (state is UpMicSucssesState) {
                  ZegoUIKitPrebuiltLiveAudioRoomController()
                      .seat
                      .audience
                      .take(int.parse(state.index));
                } else if (state is UpMicErrorState) {
                  Methods.showToast(
                    context,
                    message: state.message,
                    isError: true,
                  );
                } else if (state is LeaveMicSucssesState) {
                  ZegoLiveStreamingControllerAudioVideoMicrophoneImpl()
                      .private
                      .uninitByPrebuilt();
                  ZegoUIKitPrebuiltLiveAudioRoomController()
                      .seat
                      .speaker
                      .leave(showDialog: false);
                } else if (state is LeaveMicErrorState) {
                  Methods.showToast(
                    context,
                    message: state.message,
                    isError: true,
                  );
                }
              },
              child: Stack(
                children: [
                  IgnorePointer(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: ValueListenableBuilder(
                        valueListenable: RoomData.instance.showCp,
                        builder: (context, value, _) {
                          return value.isNotEmpty
                              ? Padding(
                                  padding: EdgeInsets.only(
                                    top: RoomData.instance.kLayoutMode ==
                                            LayoutMode.seats9
                                        ? 190.h
                                        : 90.h,
                                    left: 50.w,
                                    right: 50.w,
                                  ),
                                  child: GridView.builder(
                                    itemCount: RoomData.instance.kLayoutMode ==
                                            LayoutMode.seats12
                                        ? 9
                                        : RoomData.instance.kLayoutMode ==
                                                LayoutMode.seats16
                                            ? 12
                                            : 6,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      childAspectRatio: 1.6,
                                      mainAxisSpacing: 40.h,
                                      crossAxisSpacing: 0,
                                    ),
                                    itemBuilder: (context, index) {
                                      if (value.contains(
                                          RoomData.instance.kLayoutMode ==
                                                  LayoutMode.seats9
                                              ? index + 1
                                              : index)) {
                                        return Padding(
                                          padding: const EdgeInsets.all(10),
                                          child: ShowSVGA(
                                            svgaAssetPath:
                                                AssetsManager.cpLoveIcon,
                                            fit: BoxFit.contain,
                                          ),
                                        );
                                      } else {
                                        return const SizedBox();
                                      }
                                    },
                                  ),
                                )
                              : const SizedBox();
                        },
                      ),
                    ),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: ForegroundWidget.isKick,
                    builder: (context, isKicked, _) {
                      if (isKicked) {
                        return Positioned(
                          bottom: 60.h,
                          left: 30.w,
                          right: 30.w,
                          child: KickOutUserWidget(
                            durationKickout: RoomData.instance.durationKickout,
                            isKick: isKicked,
                          ),
                        );
                      } else {
                        return const SizedBox();
                      }
                    },
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: PkController.showPK,
                    builder: (context, showPK, _) => showPK
                        ? Positioned(
                            top: showPK ? 265.h : 235.h,
                            bottom: 415.h,
                            right: 140.w,
                            child: SVGAImage(
                              PkController.animationControllerRedTeam,
                            ),
                          )
                        : const SizedBox(),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: PkController.showPK,
                    builder: (context, showPK, _) => showPK
                        ? Positioned(
                            top: showPK ? 265.h : 235.h,
                            bottom: 415.h,
                            left: 140.w,
                            child: SVGAImage(
                              PkController.animationControllerBlueTeam,
                            ),
                          )
                        : const SizedBox(),
                  ),
                  Positioned(
                    bottom: 80.h,
                    right: Directionality.of(context) == TextDirection.rtl
                        ? null
                        : 5.w,
                    left: Directionality.of(context) == TextDirection.rtl
                        ? 5.w
                        : null,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ValueListenableBuilder<bool>(
                          valueListenable:
                              SuperBoomController.isSuperBoomVisible,
                          builder: (context, isShow, child) {
                            return isShow
                                ? const SuperBombWidget()
                                : const SizedBox();
                          },
                        ),
                        15.hBox,
                        BlocBuilder<GetCarouselBloc, GetCarouselState>(
                          bloc: di<GetCarouselBloc>(),
                          builder: (context, state) {
                            final List<CarouselEntity> sliders = state
                                .homeTopCarousels
                                .where((c) => c.type == 'event')
                                .toList();
                            return SizedBox(
                              height: 75,
                              width: 75,
                              child: ClipRRect(
                                borderRadius: 5.radius,
                                child: Stack(
                                  children: [
                                    CarouselSlider(
                                      items: List.generate(
                                        sliders.length,
                                        (index) => Padding(
                                          padding: context.paddingSymmetric(
                                              horizontal: 0),
                                          child: GestureDetector(
                                            onTap: () async {
                                              switch (sliders[index].type) {
                                                case 'normal':
                                                  break;
                                                case 'room':
                                                  Methods()
                                                      .checkIfRoomHasPassword(
                                                    context: context,
                                                    roomData: RoomEntity(
                                                      passwordStatus:
                                                          sliders[index]
                                                              .myRoomData
                                                              ?.passwordStatus,
                                                      ownerId: sliders[index]
                                                          .ownerId,
                                                      id: sliders[index]
                                                              .myRoomData
                                                              ?.id ??
                                                          0,
                                                      name: sliders[index]
                                                              .myRoomData
                                                              ?.name ??
                                                          "",
                                                      cover: sliders[index]
                                                              .myRoomData
                                                              ?.cover ??
                                                          "",
                                                      roomBackground: sliders[
                                                                  index]
                                                              .myRoomData
                                                              ?.background ??
                                                          "",
                                                      mode: sliders[index]
                                                              .myRoomData
                                                              ?.toString() ??
                                                          '',
                                                      uuidOwnerRoom:
                                                          sliders[index]
                                                                  .myRoomData
                                                                  ?.ownerUuid ??
                                                              "",
                                                      giftPrice: sliders[index]
                                                              .myRoomData
                                                              ?.giftPrice ??
                                                          "",
                                                    ),
                                                  );
                                                  break;
                                                case 'link':
                                                  final url =
                                                      sliders[index].url ?? "";
                                                  if (url.contains("wa.me") ||
                                                      url.contains(
                                                          "whatsapp.com")) {
                                                    Methods().whatsAppLink(
                                                        context, url);
                                                  } else {
                                                    if (context.mounted) {
                                                      Navigator.pushNamed(
                                                        context,
                                                        Routes.webViewEvents,
                                                        arguments: {
                                                          'url': url,
                                                          'type': 'events',
                                                        },
                                                      );
                                                    }
                                                  }
                                                  break;
                                                case 'event':
                                                  String token =
                                                      Methods.getUserToken();
                                                  String lang = HiveManager()
                                                          .getData<String>(
                                                              KeysManager
                                                                  .USER_BOX,
                                                              KeysManager
                                                                  .LANG_CODE_KEY) ??
                                                      "en";
                                                  String? baseUrl =
                                                      EndPoints.baseURL;
                                                  String? bucketName =
                                                      EndPoints.storageURL;

                                                  if (context.mounted &&
                                                      sliders[index].url !=
                                                          null &&
                                                      sliders[index]
                                                          .url!
                                                          .isNotEmpty) {
                                                    Uri originalUri = Uri.parse(
                                                        sliders[index].url!);
                                                    Map<String, String?>
                                                        updatedParams =
                                                        Map.from(originalUri
                                                            .queryParameters);

                                                    updatedParams.putIfAbsent(
                                                        'token', () => token);
                                                    updatedParams.putIfAbsent(
                                                        'lang', () => lang);
                                                    updatedParams.putIfAbsent(
                                                        'base_url',
                                                        () => baseUrl);
                                                    updatedParams.putIfAbsent(
                                                        'bucket_name',
                                                        () => bucketName);

                                                    Uri finalUri =
                                                        originalUri.replace(
                                                            queryParameters:
                                                                updatedParams);
                                                    String finalUrl =
                                                        finalUri.toString();

                                                    Navigator.pushNamed(
                                                      context,
                                                      Routes.webViewEvents,
                                                      arguments: {
                                                        'url': finalUrl,
                                                        'type': 'events',
                                                      },
                                                    );
                                                  }
                                              }
                                            },
                                            child: sliders[index].type ==
                                                    'event'
                                                ? EventSliderItem(
                                                    image: sliders[index].img,
                                                    avatar:
                                                        sliders[index].avatar,
                                                    avatar2: sliders[index]
                                                        .cpAvatar2,
                                                    name: sliders[index].cpName,
                                                    name2:
                                                        sliders[index].cpName2,
                                                    eventType: sliders[index]
                                                        .eventType,
                                                  )
                                                : ImageViewWidget(
                                                    url: sliders[index].img,
                                                    boxFit: BoxFit.fill,
                                                    width: ScreenUtil()
                                                        .screenWidth,
                                                  ),
                                          ),
                                        ),
                                      ),
                                      options: CarouselOptions(
                                        initialPage: 0,
                                        reverse: false,
                                        autoPlay: true,
                                        viewportFraction: 1,
                                        enableInfiniteScroll: true,
                                        height: 110.h,
                                        autoPlayInterval:
                                            const Duration(seconds: 5),
                                        autoPlayAnimationDuration:
                                            const Duration(milliseconds: 600),
                                        autoPlayCurve: Curves.easeInOut,
                                        enlargeCenterPage: false,
                                        onPageChanged: (index, reason) {
                                          di<GetCarouselBloc>().add(
                                              ChangeCarsouleIndex(
                                                  index: index,
                                                  type: 'homeTop'));
                                        },
                                      ),
                                    ),
                                    Positioned(
                                      left: 15,
                                      bottom: 2,
                                      child: Padding(
                                        padding: context.paddingSymmetric(
                                            vertical: 8),
                                        child: BlocBuilder<GetCarouselBloc,
                                            GetCarouselState>(
                                          bloc: di<GetCarouselBloc>(),
                                          builder: (context, state) {
                                            int currentIndex =
                                                state.topHomeIndex;

                                            return Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: List.generate(
                                                  sliders.length, (index) {
                                                bool isActive =
                                                    index == currentIndex;
                                                return AnimatedContainer(
                                                  duration: const Duration(
                                                      milliseconds: 100),
                                                  margin: const EdgeInsets
                                                      .symmetric(horizontal: 4),
                                                  width: isActive ? 6 : 4,
                                                  height: 4,
                                                  decoration: BoxDecoration(
                                                    color: isActive
                                                        ? Colors.white
                                                        : Colors.grey,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            4),
                                                  ),
                                                );
                                              }),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        15.hBox,
                        ValueListenableBuilder(
                          valueListenable: LuckyBoxVariables.notifierLuckyBox,
                          builder: (context, _, child) {
                            if (LuckyBoxVariables.luckyBoxMap['luckyBoxes'] !=
                                    [] &&
                                LuckyBoxVariables.luckyBoxMap['luckyBoxes'] !=
                                    null) {
                              return LuckyBoxIcon(
                                giftButtonCallBack: widget.giftButtonCallBack,
                                roomId: '${RoomData.instance.room.id}',
                              );
                            } else {
                              return const SizedBox();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: BlocBuilder<GiftBloc, GiftState>(
                      bloc: di<GiftBloc>(),
                      builder: (context, state) {
                        if (state.isShowGift &&
                            state.giftType == ShowGiftType.image) {
                          return ShowNormalGift(state: state);
                        } else {
                          return const SizedBox();
                        }
                      },
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: BlocBuilder<GiftBloc, GiftState>(
                      bloc: di<GiftBloc>(),
                      builder: (context, state) {
                        if (state.isShowGift &&
                            state.giftType == ShowGiftType.mp4) {
                          return state.isFamousGift == true
                              ? ValueListenableBuilder<bool>(
                                  valueListenable:
                                      RoomData.instance.minimizeGiftFamous,
                                  builder: (context, isMinimize, child) {
                                    return Stack(
                                      children: [
                                        IgnorePointer(
                                          child: CacheVideoWidget(
                                            height: isMinimize
                                                ? (ScreenUtil().screenWidth /
                                                        1.15)
                                                    .h
                                                : ScreenUtil().screenHeight,
                                            width: isMinimize
                                                ? (ScreenUtil().screenWidth /
                                                        1.15)
                                                    .w
                                                : ScreenUtil().screenWidth,
                                            videoUrl:
                                                EndPoints.getImage(state.gift),
                                            isShowGift: true,
                                          ),
                                        ),
                                        Positioned(
                                          top: 50.h,
                                          right: 20.h,
                                          child: InkWell(
                                            onTap: () async {
                                              bool newValue = !RoomData.instance
                                                  .minimizeGiftFamous.value;

                                              await HiveManager()
                                                  .saveData<bool>(
                                                KeysManager.ROOMS_BOX,
                                                KeysManager.MINIMIZE_GIFT_KEY,
                                                newValue,
                                              );
                                              RoomData
                                                  .instance
                                                  .minimizeGiftFamous
                                                  .value = newValue;
                                            },
                                            child: Icon(
                                              isMinimize
                                                  ? CupertinoIcons.fullscreen
                                                  : CupertinoIcons
                                                      .fullscreen_exit,
                                              color: Colors.white,
                                              size: 30.h,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                )
                              : Stack(
                                  children: [
                                    SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.105,
                                    ),
                                    Align(
                                      alignment: Alignment.bottomCenter,
                                      child: SizedBox(
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.730,
                                        width:
                                            MediaQuery.of(context).size.width,
                                        child: CacheVideoWidget(
                                          videoUrl:
                                              EndPoints.getImage(state.gift),
                                          isShowGift: true,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                        } else {
                          return const SizedBox();
                        }
                      },
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: BlocBuilder<AlphaGiftManagerBloc,
                        AlphaGiftManagerState>(
                      bloc: di<AlphaGiftManagerBloc>(),
                      builder: (context, state) {
                        if (state is AlphaGiftManagerShowGift) {
                          return state.isFamousGift == true
                              ? ValueListenableBuilder<bool>(
                                  valueListenable:
                                      RoomData.instance.minimizeGiftFamous,
                                  builder: (context, isMinimize, child) {
                                    return Stack(
                                      children: [
                                        CacheAlphaWidget(
                                          height: isMinimize
                                              ? (ScreenUtil().screenWidth /
                                                      1.15)
                                                  .h
                                              : ScreenUtil().screenHeight,
                                          width: isMinimize
                                              ? (ScreenUtil().screenWidth /
                                                      1.15)
                                                  .w
                                              : ScreenUtil().screenWidth,
                                          url: EndPoints.getImage(
                                              state.giftPath),
                                        ),
                                        Positioned(
                                          top: 50.h,
                                          right: 20.h,
                                          child: InkWell(
                                            onTap: () async {
                                              bool newValue = !RoomData.instance
                                                  .minimizeGiftFamous.value;
                                              await HiveManager()
                                                  .saveData<bool>(
                                                KeysManager.ROOMS_BOX,
                                                KeysManager.MINIMIZE_GIFT_KEY,
                                                newValue,
                                              );
                                              RoomData
                                                  .instance
                                                  .minimizeGiftFamous
                                                  .value = newValue;
                                            },
                                            child: Icon(
                                              isMinimize
                                                  ? CupertinoIcons.fullscreen
                                                  : CupertinoIcons
                                                      .fullscreen_exit,
                                              color: Colors.white,
                                              size: 30.h,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                )
                              : Stack(
                                  children: [
                                    SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.105,
                                    ),
                                    Align(
                                      alignment: Alignment.bottomCenter,
                                      child: CacheAlphaWidget(
                                        url: EndPoints.getImage(state.giftPath),
                                      ),
                                    ),
                                  ],
                                );
                        } else {
                          return const SizedBox();
                        }
                      },
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: BlocBuilder<GiftBloc, GiftState>(
                      bloc: di<GiftBloc>(),
                      builder: (context, state) {
                        if (state.isShowGift == true &&
                            (state.giftType == ShowGiftType.svga)) {
                          return state.isFamousGift == true
                              ? ValueListenableBuilder<bool>(
                                  valueListenable:
                                      RoomData.instance.minimizeGiftFamous,
                                  builder: (context, isMinimize, child) {
                                    return Stack(
                                      children: [
                                        CacheSvgaWidget(
                                          url: EndPoints.getImage(state.gift),
                                          height: isMinimize
                                              ? (ScreenUtil().screenWidth /
                                                      1.15)
                                                  .h
                                              : ScreenUtil().screenHeight,
                                          width: isMinimize
                                              ? (ScreenUtil().screenWidth /
                                                      1.15)
                                                  .w
                                              : ScreenUtil().screenWidth,
                                          isShowGift: true,
                                        ),
                                        Positioned(
                                          top: 50.h,
                                          right: 20.h,
                                          child: InkWell(
                                            onTap: () async {
                                              bool newValue = !RoomData.instance
                                                  .minimizeGiftFamous.value;
                                              await HiveManager()
                                                  .saveData<bool>(
                                                KeysManager.ROOMS_BOX,
                                                KeysManager.MINIMIZE_GIFT_KEY,
                                                newValue,
                                              );
                                              RoomData
                                                  .instance
                                                  .minimizeGiftFamous
                                                  .value = newValue;
                                            },
                                            child: Icon(
                                              isMinimize
                                                  ? CupertinoIcons.fullscreen
                                                  : CupertinoIcons
                                                      .fullscreen_exit,
                                              color: Colors.white,
                                              size: 30.h,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                )
                              : CacheSvgaWidget(
                                  url: EndPoints.getImage(state.gift),
                                  isShowGift: true,
                                );
                        } else {
                          return const SizedBox();
                        }
                      },
                    ),
                  ),
                  BlocBuilder<GiftBloc, GiftState>(
                    bloc: di<GiftBloc>(),
                    builder: (context, state) {
                      if (state.isShowGift == true &&
                          state.gift != "" &&
                          state.giftType == ShowGiftType.vap) {
                        return state.isFamousGift == true
                            ? ValueListenableBuilder<bool>(
                                valueListenable:
                                    RoomData.instance.minimizeGiftFamous,
                                builder: (context, isMinimize, child) {
                                  return Stack(
                                    children: [
                                      IgnorePointer(
                                        child: CachedVapWidget(
                                          url: EndPoints.getImage(state.gift),
                                          height: isMinimize
                                              ? (ScreenUtil().screenWidth /
                                                      1.15)
                                                  .h
                                              : ScreenUtil().screenHeight,
                                          width: isMinimize
                                              ? (ScreenUtil().screenWidth /
                                                      1.15)
                                                  .w
                                              : ScreenUtil().screenWidth,
                                        ),
                                      ),
                                      Positioned(
                                        top: 50.h,
                                        right: 20.h,
                                        child: InkWell(
                                          onTap: () async {
                                            bool newValue = !RoomData.instance
                                                .minimizeGiftFamous.value;
                                            await HiveManager().saveData<bool>(
                                              KeysManager.ROOMS_BOX,
                                              KeysManager.MINIMIZE_GIFT_KEY,
                                              newValue,
                                            );
                                            RoomData.instance.minimizeGiftFamous
                                                .value = newValue;
                                          },
                                          child: Icon(
                                            isMinimize
                                                ? CupertinoIcons.fullscreen
                                                : CupertinoIcons
                                                    .fullscreen_exit,
                                            color: Colors.white,
                                            size: 30.h,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              )
                            : IgnorePointer(
                                child: Stack(
                                  children: [
                                    SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.105,
                                    ),
                                    SizedBox(
                                      height: state.isShowIntroFullScreen
                                          ? MediaQuery.of(context).size.height
                                          : MediaQuery.of(context).size.height *
                                              0.730,
                                      width: MediaQuery.of(context).size.width,
                                      child: CachedVapWidget(
                                        url: EndPoints.getImage(state.gift),
                                        height: ScreenUtil().screenHeight,
                                        width: ScreenUtil().screenWidth,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                      } else {
                        return const SizedBox();
                      }
                    },
                  ),
                  if (MainController.streamType.value == "audio")
                    MusicWidget(room: RoomData.instance.room),
                  BlocConsumer<LuckyGiftBannerBloc, LuckyGiftBannerState>(
                    bloc: di<LuckyGiftBannerBloc>(),
                    listener: (context, state) {
                      if (state is SendLuckyGiftSucssesState) {
                        RoomData.instance.myCoins.value =
                            state.data.userCoins ?? "";
                        di<GiftBloc>().add(
                          UpdateRoomGiftsPriceEvent(
                            price: state.data.giftPrice ?? "",
                          ),
                        );
                        LuckyGiftController.instance.tempLuckyGiftData
                            .add(state.data);

                        return;
                      } else if (state is SendLuckyGiftErrorStateState) {
                        Methods.showToast(
                          context,
                          message: state.error,
                          isError: true,
                        );
                        return;
                      }
                    },
                    builder: (context, state) {
                      if (state is SendLuckyGiftSucssesState) {
                        return Positioned(
                          top: 450.h,
                          left: 20,
                          child: LuckGiftBannerWidget(
                            reciverName: state.data.receiverName ?? "",
                            giftNum: state.giftNum,
                            giftImage: state.data.giftImage ?? "",
                            totalWin: state.totalWin,
                          ),
                        );
                      } else if (state is SendLuckyGiftLoadingState) {
                        if (state.data == null) {
                          return const SizedBox();
                        } else {
                          return Positioned(
                            top: 450.h,
                            left: 20,
                            child: LuckGiftBannerWidget(
                              reciverName: state.data?.receiverName ?? "",
                              giftNum: state.giftNum ?? 0,
                              giftImage: state.data?.giftImage ?? "",
                              totalWin: state.totalWin ?? 0,
                            ),
                          );
                        }
                      } else {
                        return const SizedBox();
                      }
                    },
                  ),
                  BlocBuilder<LuckyGiftBannerForReciverBloc,
                      LuckyGiftBannerForReciverState>(
                    bloc: di<LuckyGiftBannerForReciverBloc>(),
                    builder: (context, state) {
                      if (state is LuckyGiftBannerForReciverSucssesState) {
                        return Positioned(
                          top: 510.h,
                          left: 20,
                          child: LuckGiftBannerWidget(
                            senderImg: state.senderImg,
                            senderName: state.senderName,
                            reciverName: state.receiverName,
                            giftNum: state.giftNum,
                            giftImage: state.giftImage,
                            totalWin: state.totalWin,
                          ),
                        );
                      } else {
                        return const SizedBox();
                      }
                    },
                  ),
                  BlocBuilder<LuckyGiftAnaimationManagerBloc,
                      LuckyGiftAnaimationManagerState>(
                    bloc: di<LuckyGiftAnaimationManagerBloc>(),
                    builder: (context, state) {
                      if (state is LuckyGiftAnimationSucssesState) {
                        return Stack(
                          children: [...state.data!],
                        );
                      } else {
                        return const SizedBox();
                      }
                    },
                  ),
                  ValueListenableBuilder<Map<String, dynamic>?>(
                    valueListenable: ShowEntroWidget.showEntro,
                    builder: (context, data, _) {
                      if (data != null &&
                          data['wappelImage'] != null &&
                          data['wappelImage'] != "") {
                        return Positioned(
                          bottom: 300.h,
                          child: ShowEntroWidget(
                            userIntroData: data,
                          ),
                        );
                      } else {
                        return const SizedBox();
                      }
                    },
                  ),
                  ValueListenableBuilder<String>(
                    valueListenable: SuperBoomController.superBoomVideo,
                    builder: (context, data, _) {
                      return data != ""
                          ? CacheAlphaWidget(url: data)
                          : const SizedBox();
                    },
                  ),
                  BlocBuilder<LuckyGiftWinBloc, LuckyGiftWinState>(
                    bloc: di<LuckyGiftWinBloc>(),
                    builder: (context, state) {
                      if (state is LuckyGiftWinQueueUpdated &&
                          state.queue.isNotEmpty) {
                        final item = state.queue.first;
                        return Positioned(
                          top: 350.h,
                          left: 0,
                          right: 0,
                          child: LuckyGiftWin(
                            winTimes: item['winTimes'],
                            winnerImage: item['winnerImage'] ?? '',
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
