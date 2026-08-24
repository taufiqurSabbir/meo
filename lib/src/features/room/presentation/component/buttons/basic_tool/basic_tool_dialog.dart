import 'dart:convert';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/services/dynamic_link_handler.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/room/presentation/black_list_in_room/view/black_list_room_page.dart';
import 'package:general/src/features/room/presentation/component/buttons/basic_tool/choose_mode_room.dart';
import 'package:general/src/features/room/presentation/component/buttons/basic_tool/room_effect_dailog.dart';
import 'package:general/src/features/room/presentation/lucky_box/lucky_box.dart';
import 'package:general/src/features/room/presentation/manager/manager_pk/pk_bloc.dart';
import 'package:general/src/features/room/presentation/manager/manager_pk/pk_events.dart';
import 'package:general/src/features/room/presentation/music/bloc/music_bloc.dart';
import 'package:general/src/features/room/presentation/music/view/music_page.dart';
import 'package:general/src/features/room/presentation/theme/view/theme_dialog.dart';
import 'package:general/src/features/room/presentation/youtube/bloc/youtube/youtube_bloc.dart';
import 'package:general/src/features/room/presentation/youtube/bloc/youtube/youtube_event.dart';
import 'package:general/src/features/room/presentation/youtube/privacy_dialog.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/beauty_effects/zego_beauty_effect_sheet.dart';
import 'package:general/src/features/room_live/compnents/live_room_header/live_room_header.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zego_express_engine/zego_express_engine.dart';

import '../../../../../room_live/controllers/main_controller.dart';
import '../../../manager/check_admin_owner_manager/check_admin_owner_bloc.dart';

part 'basic_tool_item.dart';

class ToolConfig {
  final String title;
  final String image;
  final double? height;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onTap;
  final bool Function(BuildContext, BasicToolDialog) isVisible;
  final Widget? additionalWidget;

  ToolConfig({
    required this.title,
    required this.image,
    this.height,
    this.color,
    this.icon,
    this.onTap,
    required this.isVisible,
    this.additionalWidget,
  });
}

class BasicToolDialog extends StatefulWidget {
  final String ownerId;
  final String userId;
  final bool isAdmin;
  final bool isOnMic;
  final EnterRoomModel roomData;

  const BasicToolDialog({
    super.key,
    required this.roomData,
    required this.ownerId,
    required this.userId,
    required this.isOnMic,
    required this.isAdmin,
  });

  @override
  State<BasicToolDialog> createState() => _BasicToolDialogState();
}

class _BasicToolDialogState extends State<BasicToolDialog> {
  late bool isAudio;

  @override
  void initState() {
    super.initState();
    isAudio = MainController.streamType.value == "audio";

    if (widget.ownerId == widget.userId) {
      di<MangerGetVipPrevBloc>().add(const GetVipPrevEvent());
    }
  }

  List<ToolConfig> _getAudioToolConfigs() => [
        ToolConfig(
          title: StringManager.luckyNumGame.tr(),
          image: AssetsManager.number12,
          color: ColorManager.whiteColor,
          isVisible: (context, widget) => true,
          onTap: () {
            Navigator.pop(context);
            ZegoUIKit.instance.sendInRoomMessage(
              ZegoInRoomMessage.jsonBody(
                message:
                    "${Random().nextInt(9)},${Random().nextInt(9)},${Random().nextInt(9)}",
                attributes: {
                  StringManager.gameType: StringManager.luckyNumGame,
                  "img": MyDataModel.getInstance().profile?.image ?? "",
                  "bu": MyDataModel.getInstance().bubble ?? "",
                  "buId": MyDataModel.getInstance().bubbleId.toString(),
                  "sL": MyDataModel.getInstance().level?.senderImage ?? "",
                  "rL": MyDataModel.getInstance().level?.receiverImage ?? "",
                  "v": MyDataModel.getInstance().vip1?.img1 ?? "",
                  "c": MyDataModel.getInstance().vip1?.colorName ?? "",
                  'type': 'games'
                },
              ),
            );
          },
          additionalWidget: Positioned(
            top: 8,
            left: 10,
            child: Container(
              padding: context.paddingSymmetric(horizontal: 2, vertical: 1),
              decoration: BoxDecoration(
                color: ColorManager.greyTextColor,
                borderRadius: 10.radius.copyWith(bottomRight: 0.radiusCircular),
              ),
              child: Text(
                StringManager.free.tr(),
                style: context.bodySmall
                    .colorExt(ColorManager.whiteColor)
                    .size(10),
              ),
            ),
          ),
        ),

        ToolConfig(
          title: StringManager.rpsGameKey.tr(),
          image: AssetsManager.rpsGameIcon,
          color: ColorManager.whiteColor,
          isVisible: (context, widget) => true,
          onTap: () {
            Navigator.pop(context);
            ZegoUIKit.instance.sendInRoomMessage(ZegoInRoomMessage.jsonBody(
                message: "${Random().nextInt(3)}",
                attributes: {
                  StringManager.gameType: StringManager.rps,
                  "img": MyDataModel.getInstance().profile?.image ?? "",
                  "bu": MyDataModel.getInstance().bubble ?? "",
                  "buId": MyDataModel.getInstance().bubbleId.toString(),
                  "sL": MyDataModel.getInstance().level?.senderImage ?? "",
                  "rL": MyDataModel.getInstance().level?.receiverImage ?? "",
                  "v": MyDataModel.getInstance().vip1?.img1 ?? "",
                  "c": MyDataModel.getInstance().vip1?.colorName ?? "",
                  'type': 'games'
                }));
          },
          additionalWidget: Positioned(
            top: 8,
            left: 10,
            child: Container(
              padding: context.paddingSymmetric(horizontal: 2, vertical: 1),
              decoration: BoxDecoration(
                color: ColorManager.greyTextColor,
                borderRadius: 10.radius.copyWith(bottomRight: 0.radiusCircular),
              ),
              child: Text(
                StringManager.free.tr(),
                style: context.bodySmall
                    .colorExt(ColorManager.whiteColor)
                    .size(10),
              ),
            ),
          ),
        ),
        ToolConfig(
          title: StringManager.diceGame,
          image: AssetsManager.dices,
          color: ColorManager.whiteColor,
          isVisible: (context, widget) => true,
          onTap: () {
            Navigator.pop(context);
            ZegoUIKit.instance.sendInRoomMessage(
              ZegoInRoomMessage.jsonBody(
                message: "${Random().nextInt(6)}",
                attributes: {
                  StringManager.gameType: StringManager.diceGame,
                  "img": MyDataModel.getInstance().profile?.image ?? "",
                  "bu": MyDataModel.getInstance().bubble ?? "",
                  "buId": MyDataModel.getInstance().bubbleId.toString(),
                  "sL": MyDataModel.getInstance().level?.senderImage ?? "",
                  "rL": MyDataModel.getInstance().level?.receiverImage ?? "",
                  "v": MyDataModel.getInstance().vip1?.img1 ?? "",
                  "c": MyDataModel.getInstance().vip1?.colorName ?? "",
                  'type': 'games'
                },
              ),
            );
          },
          additionalWidget: Positioned(
            top: 8,
            left: 10,
            child: Container(
              padding: context.paddingSymmetric(horizontal: 2, vertical: 1),
              decoration: BoxDecoration(
                color: ColorManager.greyTextColor,
                borderRadius: 10.radius.copyWith(bottomRight: 0.radiusCircular),
              ),
              child: Text(
                StringManager.free.tr(),
                style: context.bodySmall
                    .colorExt(ColorManager.whiteColor)
                    .size(10),
              ),
            ),
          ),
        ),
        ToolConfig(
          title: LockRoomDialog.roomIsLoked
              ? StringManager.unlockRoom.tr()
              : StringManager.lockRoom.tr(),
          image: AssetsManager.lockRoomIcon,
          isVisible: (context, widget) => widget.ownerId == widget.userId,
          onTap: () {
            Navigator.pop(context);
            if (LockRoomDialog.roomIsLoked) {
              showDialog(
                context: context,
                builder: (context) => AnimatedDialog(
                  title: StringManager.unLockRoom.tr(),
                  description: StringManager.unLockRoomMsg.tr(),
                  onTap: () {
                    di<OnRoomBloc>().add(RemovePassRoomEvent(
                        roomId: widget.roomData.id.toString()));
                    LockRoomDialog.roomIsLoked = false;
                    Navigator.pop(context);
                  },
                ),
              );
            } else {
              bottomDailog(
                context: context,
                // height: ScreenUtil().screenHeight * 0.5,
                color: ColorManager.transparent,
                widget: const LockRoomDialog(),
              );
            }
          },
        ),
        //////////////////////////////////////////////////////////////////
        ToolConfig(
          title: StringManager.theme.tr(),
          image: AssetsManager.themeIcon,
          height: 35.h,
          isVisible: (context, widget) => widget.ownerId == widget.userId,
          onTap: () {
            Navigator.pop(context);
            bottomDailog(
              context: context,
              widget: ThemePage(ownerId: widget.ownerId),
            );
          },
        ),
        ToolConfig(
          title: StringManager.luckyBox.tr(),
          image: AssetsManager.luckyBox,
          height: 35.h,
          isVisible: (context, widget) => true,
          onTap: () {
            Navigator.pop(context);
            di<LuckyBoxBloc>().add(GetLuckyBoxesEvent());
            bottomDailog(
              context: context,
              widget: LuckyBox(
                roomData: widget.roomData,
              ),
            );
          },
        ),
        ToolConfig(
          title: StringManager.micMode.tr(),
          image: AssetsManager.micMode,
          isVisible: (context, widget) => widget.ownerId == widget.userId,
          onTap: () {
            if (PkController.isPK.value || PkController.showPK.value) {
              Methods.showToast(
                context,
                message: StringManager.closePkFirst.tr(),
                isError: true,
              );
            } else if (RoomData.instance.kLayoutMode == LayoutMode.cinemaMode) {
              Methods.showToast(
                context,
                message: StringManager.closeCinemaMode.tr(),
                isError: true,
              );
            } else {
              Navigator.pop(context);
              bottomDailog(
                context: context,
                widget: ChooseModeRoom(
                  roomId: widget.roomData.id.toString(),
                  modeRoom: widget.roomData.mode.toString(),
                ),
              );
            }
          },
        ),
        ToolConfig(
          title: StringManager.pk.tr(),
          image: AssetsManager.pkRoom,
          isVisible: (context, widget) => widget.ownerId == widget.userId,
          onTap: () {
            if (widget.roomData.mode != '3') {
              Methods.showToast(
                context,
                message: StringManager.cantOpenPk.tr(),
              );
            } else if (RoomData.instance.kLayoutMode == LayoutMode.cinemaMode) {
              Methods.showToast(
                context,
                message: StringManager.closeCinemaMode.tr(),
                isError: true,
              );
            } else if (RoomData.instance.isCharismaVisible.value) {
              Methods.showToast(
                context,
                message: StringManager.closeCharisma.tr(),
                isError: true,
              );
            } else if (PKWidget.isStartPK.value) {
              Methods.showToast(
                context,
                message: StringManager.cantClosePk.tr(),
              );
            } else {
              Navigator.pop(context);
              showDialog(
                barrierDismissible: false,
                context: context,
                builder: (_) => const LoadingWidget(color: ColorManager.white),
              );
              Navigator.pop(context);
              activePK();
              di<PKBloc>().add(ShowPKEvent(
                roomId: widget.roomData.id.toString(),
              ));
            }
          },
        ),
        ToolConfig(
          title: StringManager.effect.tr(),
          image: AssetsManager.effect,
          isVisible: (context, widget) => true,
          onTap: () {
            Navigator.pop(context);
            bottomDailog(
              context: context,
              widget: const RoomEffectDailog(),
            );
          },
        ),
        ToolConfig(
          title: StringManager.music.tr(),
          image: AssetsManager.musicIcon,
          isVisible: (context, widget) =>
              widget.ownerId == widget.userId || widget.isAdmin,
          onTap: () {
            di<CheckAdminOwnerBloc>().add(CheckAdminOwnerEvent(
              context: context,
              params: CheckAdminOwnerParam(
                roomId: widget.roomData.id.toString(),
                type: 'music',
              ),
              callback: () async {
                final state =
                    ZegoUIKit.instance.getMediaPlayStateNotifier().value;
                if (state == ZegoUIKitMediaPlayState.playing ||
                    (isAudio
                        ? !di<MusicAudioBloc>().state.isPlayingSong
                        : !di<MusicSingleLiveBloc>().state.isSongPlaying)) {
                  final mapZego = {
                    "messageContent": {"message": "destroyMusic"}
                  };
                  final map = jsonEncode(mapZego);
                  ZegoUIKit.instance.sendInRoomCommand(map, []);

                  await Permission.audio.request();
                  di<MusicAudioBloc>().add(GetMusicAudioListEvent(callback: () {
                    context.popRoute();

                    if (di<MusicAudioBloc>().state.musicesInRoom.isEmpty) {
                      Navigator.pushNamed(context, Routes.musicList);
                    } else {
                      bottomDailog(
                        context: context,
                        widget: MusicPage(
                          ownerId: widget.ownerId,
                        ),
                      );
                    }
                  }));
                } else {
                  await Permission.audio.request();
                  di<MusicAudioBloc>().add(GetMusicAudioListEvent(callback: () {
                    context.popRoute();

                    if (di<MusicAudioBloc>().state.musicesInRoom.isEmpty) {
                      Navigator.pushNamed(context, Routes.musicList);
                    } else {
                      bottomDailog(
                        context: context,
                        widget: MusicPage(
                          ownerId: widget.ownerId,
                        ),
                      );
                    }
                  }));
                }
              },
            ));
          },
        ),
        ToolConfig(
          title: StringManager.cinemaMode.tr(),
          image: AssetsManager.cinema,
          isVisible: (context, widget) =>
              widget.ownerId == widget.userId &&
              ConstantsManager.isShowCinemaMode,
          additionalWidget: Padding(
            padding: EdgeInsets.only(bottom: 25.h, right: 20.w),
            child: Container(
              decoration: BoxDecoration(
                color: RoomData.instance.kLayoutMode == LayoutMode.cinemaMode
                    ? ColorManager.redAccount
                    : ColorManager.green,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Text(
                  RoomData.instance.kLayoutMode == LayoutMode.cinemaMode
                      ? "Off"
                      : "On",
                  style:
                      context.bodyMedium.colorExt(ColorManager.white).size(8),
                ),
              ),
            ),
          ),
          onTap: () {
            if (RoomData.instance.kLayoutMode == LayoutMode.cinemaMode) {
              RoomData.instance.runningCinemaMode = false;
              Future.delayed(const Duration(milliseconds: 50), () {
                di<OnRoomBloc>().add(ChangeModeRoomEvent(
                  roomId: widget.roomData.id.toString(),
                  roomMode: '3',
                  gameId: "",
                ));
                di<YoutubeBloc>().add(const InitialViewYoutubeVideoEvent());
                di<YoutubeBloc>().add(const DisposeViewYoutubeVideoEvent());
                Navigator.pop(context);
              });
            } else {
              if (PkController.showPK.value || PkController.isPK.value) {
                Methods.showToast(
                  context,
                  message: StringManager.closePkFirst.tr(),
                  isError: true,
                );
              } else if (RoomData.instance.isCharismaVisible.value) {
                Methods.showToast(
                  context,
                  message: StringManager.closeCharisma.tr(),
                );
              } else {
                showDialog(
                  context: context,
                  builder: (context) => PrivacyDialog(
                    roomId: widget.roomData.id.toString(),
                  ),
                ).then((_) => Navigator.pop(context));
              }
            }
          },
        ),
        ToolConfig(
          title: StringManager.cleanComments.tr(),
          image: AssetsManager.clearChat,
          height: 35.h,
          isVisible: (context, widget) =>
              widget.ownerId == widget.userId || widget.isAdmin,
          onTap: () {
            Navigator.pop(context);
            di<CheckAdminOwnerBloc>().add(CheckAdminOwnerEvent(
              context: context,
              params: CheckAdminOwnerParam(
                roomId: widget.roomData.id.toString(),
                type: 'cleat_chat',
              ),
              callback: () {
                showDialog(
                  context: navKey.currentState!.context,
                  builder: (context) => AnimatedDialog(
                    title: StringManager.cleanComments.tr(),
                    description: StringManager.areYouSureDeleteChat.tr(),
                    conText: StringManager.confirm.tr(),
                    onTap: () {
                      ZegoUIKit.instance.clearMessage();
                      final mapInformation = {
                        "messageContent": {"message": "removeChat"}
                      };
                      final map = jsonEncode(mapInformation);
                      ZegoUIKit.instance.sendInRoomCommand(map, []);
                      Navigator.pop(context);
                    },
                  ),
                );
              },
            ));
          },
        ),
        ToolConfig(
          title: StringManager.admin.tr(),
          image: AssetsManager.admins,
          isVisible: (context, widget) =>
              widget.ownerId == widget.userId || widget.isAdmin,
          onTap: () {
            Navigator.pop(context);
            bottomDailog(
              context: context,
              widget: AdminsRoomPage(
                isRoomManager: false,
                ownerId: widget.ownerId,
              ),
            );
          },
        ),
        ToolConfig(
          title: StringManager.hideRoom.tr(),
          image: AssetsManager.hideRoom,
          isVisible: (context, widget) => widget.ownerId == widget.userId,
          onTap: () {
            final state = di<MangerGetVipPrevBloc>().state;
            if (state.requestState == RequestState.loaded) {
              final reslt =
                  state.data.firstWhere((element) => element.key == "room");
              if (reslt.isAllowToUser != true) {
                showDialog(
                  context: context,
                  builder: (context) => AnimatedDialog(
                    onTap: () {
                      context.popRoute();
                      context.pushNamedRoute(Routes.vipScreen);
                    },
                    description: StringManager.thisFeatureisNotAvailableForYou(
                      vip: reslt.mine.toString(),
                    ).tr(),
                    title: reslt.titleAr ?? '',
                  ),
                );
              } else {
                di<PrivacyBloc>().add(
                  reslt.isActive == false
                      ? ActivePrivacy(type: "room")
                      : DisposePrivacy(type: "room"),
                );
                Navigator.pop(context);
              }
            }
          },
        ),
        ToolConfig(
          title: StringManager.blockList.tr(),
          image: AssetsManager.userBlock,
          isVisible: (context, widget) => widget.ownerId == widget.userId,
          onTap: () {
            context.popRoute();
            bottomDailog(
              context: context,
              widget: BlockListRoomPage(
                roomId: widget.roomData.id.toString(),
              ),
            );
          },
        ),
        ToolConfig(
          title: RoomData.instance.isCommentsClosed.value
              ? StringManager.unlockComments.tr()
              : StringManager.lockComments.tr(),
          image: AssetsManager.closeComments,
          height: 25.h,
          color: ColorManager.whiteColor,
          isVisible: (context, widget) =>
              widget.ownerId == widget.userId || widget.isAdmin,
          onTap: () {
            if (RoomData.instance.isCommentsClosed.value) {
              RoomData.instance.isCommentsClosed.value = false;
              di<OnRoomBloc>().add(
                UnLockCommentsEvent(
                  roomId: widget.roomData.id.toString(),
                ),
              );
            } else {
              RoomData.instance.isCommentsClosed.value = true;
              di<OnRoomBloc>().add(
                LockCommentsEvent(
                  roomId: widget.roomData.id.toString(),
                ),
              );
            }
          },
        ),
      ];

  List<ToolConfig> _getSingleLiveToolConfigs() => [
        ToolConfig(
          title: "Beauty",
          image: "",
          color: ColorManager.whiteColor,
          icon: Icons.face_retouching_natural,
          isVisible: (context, widget) =>
              (widget.ownerId == widget.userId) && ConstantsManager.hasFilter,
          onTap: () {
            context.popRoute();
            showBeautyEffectSheet(context);
          },
        ),
        ToolConfig(
          title: StringManager.switchCamera.tr(),
          image: AssetsManager.switchCamera,
          isVisible: (context, widget) =>
              widget.ownerId == widget.userId || widget.isAdmin,
          onTap: () async {
            MainController.isFrontCamera.value =
                !MainController.isFrontCamera.value;
            MainController.isFrontCamera.notifyListeners();
            ZegoExpressEngine.instance
                .useFrontCamera(MainController.isFrontCamera.value);

            if (MainController.isFrontCamera.value) {
              await ZegoExpressEngine.instance.setVideoMirrorMode(
                ZegoVideoMirrorMode.BothMirror,
              );
            } else {
              await ZegoExpressEngine.instance.setVideoMirrorMode(
                ZegoVideoMirrorMode.NoMirror,
              );
            }
          },
        ),
        ToolConfig(
          title: StringManager.video.tr(),
          image: MainController.mutedVideoUsers.value
                  .contains(int.parse(widget.ownerId))
              ? AssetsManager.videoOff
              : AssetsManager.videoOn,
          color: Colors.white,
          isVisible: (context, widget) =>
              widget.ownerId == widget.userId || widget.isAdmin,
          onTap: () {
            MainController().toggleCamera(int.parse(widget.ownerId));
          },
        ),
        ToolConfig(
          title: StringManager.luckyBox.tr(),
          image: AssetsManager.luckyBox,
          height: 35.h,
          isVisible: (context, widget) => true,
          onTap: () {
            Navigator.pop(context);
            di<LuckyBoxBloc>().add(GetLuckyBoxesEvent());
            bottomDailog(
              context: context,
              widget: LuckyBox(
                roomData: widget.roomData,
              ),
            );
          },
        ),
        ToolConfig(
          title: StringManager.share.tr(),
          image: "",
          icon: CupertinoIcons.arrowshape_turn_up_right,
          color: ColorManager.white,
          isVisible: (context, widget) =>
              true, // always visible, change if needed
          onTap: () async {
            LiveRoomHeader.isShareDialogOpen = true;
            String link = await DynamicLinkHandler.instance.createDynamicLink(
              RoomData.instance.room.id.toString(),
              'room',
            );
            Share.share(link);
          },
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final hasSpeaker = MainController.streamType.value != "single_live";

    final tools = (MainController.streamType.value == 'single_live')
        ? _getSingleLiveToolConfigs()
            .where((tool) => tool.isVisible(context, widget))
            .toList()
        : _getAudioToolConfigs()
            .where((tool) => tool.isVisible(context, widget))
            .toList();
    Widget gamesWidget = BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
      bloc: di<FetchUserDataBloc>(),
      builder: (context, state) {
        if (state.userEntity?.gameAvailable == true) {
          return GestureDetector(
            onTap: () {
              if (HomePage.isConnectToInternet == true) {
                Navigator.pop(context);
                bottomDailog(
                  context: navKey.currentState!.context,
                  widget: GamesView(
                    roomId: widget.roomData.id.toString(),
                  ),
                );
              } else {
                Methods.showToast(
                  context,
                  message: StringManager.pleaseCheckInternet.tr(),
                  isError: true,
                );
              }
            },
            child: BasicToolItem(
              title: StringManager.games.tr(),
              image: AssetsManager.gameIconHome,
              color: ColorManager.whiteColor,
            ),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
    return Container(
      height: widget.ownerId == widget.userId ? 360.h : 250.h,
      padding: context.paddingSymmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: ColorManager.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(15.r),
          topLeft: Radius.circular(15.r),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            3.hBox,
            Padding(
              padding: context.paddingOnly(top: 8, start: 10),
              child: Text(
                StringManager.basicTools.tr(),
                style: context.bodyMedium.bold
                    .colorExt(ColorManager.whiteColor)
                    .size(18),
              ),
            ),
            5.hBox,
            // Dynamic grid of tools
            BlocBuilder<MangerGetVipPrevBloc, MangerGetVipPrevState>(
              bloc: di<MangerGetVipPrevBloc>(),
              builder: (context, state) {
                return GridView.builder(
                  shrinkWrap: true,
                  padding: context.paddingZero(),
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 5,
                    mainAxisSpacing: 5,
                    childAspectRatio: 1,
                  ),
                  itemCount: tools.length + 1,
                  // +1 for SpeakerButton
                  itemBuilder: (context, index) {
                    if (index == 0 && hasSpeaker) {
                      return SpeakerButton(roomData: widget.roomData);
                    } else if (index == tools.length + (hasSpeaker ? 1 : 0)) {
                      return gamesWidget;
                    }
                    final tool = tools[index - (hasSpeaker ? 1 : 0)];

                    return ValueListenableBuilder(
                      valueListenable: tool.title.contains(StringManager.pk)
                          ? PKWidget.isStartPK
                          : tool.title.contains(StringManager.comments)
                              ? RoomData.instance.isCommentsClosed
                              : tool.title.contains(StringManager.video)
                                  ? MainController.mutedVideoUsers
                                  : ValueNotifier<bool>(false),
                      builder: (context, value, _) => InkWell(
                        onTap: tool.onTap,
                        child: Stack(
                          alignment: AlignmentDirectional.bottomEnd,
                          children: [
                            BasicToolItem(
                              title: tool.title
                                      .contains(StringManager.hideRoom.tr())
                                  ? (state.requestState ==
                                              RequestState.loaded &&
                                          state.data.any((e) => e.key == "room")
                                      ? (state.data
                                                  .firstWhere(
                                                      (e) => e.key == "room")
                                                  .isActive ??
                                              false)
                                          ? StringManager.showRoom.tr()
                                          : StringManager.hideRoom.tr()
                                      : StringManager.hideRoom.tr())
                                  : tool.title,
                              image: tool.title.contains(StringManager.video)
                                  ? MainController.mutedVideoUsers.value
                                          .contains(int.parse(widget.ownerId))
                                      ? AssetsManager.videoOff
                                      : AssetsManager.videoOn
                                  : tool.image,
                              icon: tool.icon,
                              height: tool.height,
                              color: tool.color,
                            ),
                            if (tool.additionalWidget != null)
                              tool.additionalWidget!,
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
