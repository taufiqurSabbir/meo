import 'dart:convert';

import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/core/widgets/cache/cache_alpha_widget.dart';
import 'package:general/src/core/widgets/cache/cache_vap_widget.dart';
import 'package:general/src/core/widgets/cache/cache_video_widget.dart';
import 'package:general/src/core/widgets/gender_widget.dart';
import 'package:general/src/core/widgets/id_with_copy.dart';
import 'package:general/src/core/widgets/vip_container.dart';
import 'package:general/src/features/auth/data/model/vip_frames_model.dart';
import 'package:general/src/features/auth/domain/entities/user_entity.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_event.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_state.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/component/profile/widgets/follow_button.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/presentation/manager/kick_microphone_manager/kick_microphone_bloc.dart';
import '../../../../../../zego/zego_uikit_prebuilt_live_audio_room/src/core/core_managers.dart';
import '../../../room.dart';
import 'bloc/extra_data_profile_bloc.dart';
import 'component/profile_permission_menu.dart';
import 'component/second_card_body.dart';

class ProfileBody extends StatefulWidget {
  final EnterRoomModel roomData;
  final UserInRoomModel userData;
  final bool isMyProfile;
  final String userId;

  const ProfileBody({
    super.key,
    required this.roomData,
    required this.userData,
    required this.isMyProfile,
    required this.userId,
  });

  @override
  State<ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<ProfileBody> {
  String vipImage = '';
  String vipType = '';
  String vipId = '';
  bool? halfImageProfile;
  ValueNotifier<Color?> backgroundColor =
      ValueNotifier<Color?>(ColorManager.whiteColor);
  late final GetUserBadgesBloc getUserBadgesBloc;

  @override
  void initState() {
    di<FetchExtraDataBloc>().add(FetchExtraDataProfile(userId: widget.userId));
    getUserBadgesBloc = di<GetUserBadgesBloc>(instanceName: 'registerFactory');
    getUserBadgesBloc.add(GetUserBadgesData(id: int.parse(widget.userId)));

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final jsonData = HiveManager().getData(
      KeysManager.FRAMES_BOX,
      KeysManager.VIP_FRAMES_KEY,
    );

    if (jsonData != null) {
      for (var item in jsonDecode(jsonData)) {
        final vipFrame = VipFramesModel.fromJson(item);
        if (vipFrame.id.toString() ==
            (widget.userData.profileFrameId ?? '0').toString()) {
          vipImage = vipFrame.image ?? '';
          halfImageProfile = vipFrame.isHalfFrame ?? false;
          vipType = vipFrame.imageType ?? '';
          vipId = '${vipFrame.id ?? '0'}';
          break;
        }
      }
    }

    final hasProfileFrame = (widget.userData.profileFrameId != "");
    final screenWidth = ScreenUtil().screenWidth;

    backgroundColor.value = vipImage.isEmpty
        ? ColorManager.whiteGrey
        : halfImageProfile == true
            ? ColorManager.whiteGrey
            : hasProfileFrame
                ? ColorManager.transparent
                : ColorManager.whiteGrey;

    Widget buildProfileFrame({required bool ignorePointer}) {
      final Widget frameWidget = Methods().isSvgaFile(vipImage)
          ? CacheSvgaWidget(
              url: vipImage,
              boxFit: BoxFit.fill,
              width: screenWidth,
              detectError: () {
                backgroundColor.value = ColorManager.whiteColor;
              },
            )
          : vipType == 'mp4'
              ? CacheVideoWidget(
                  videoUrl: vipImage,
                  width: screenWidth,
                  isReels: true,
                  detectError: () {
                    backgroundColor.value = ColorManager.whiteColor;
                  },
                )
              : vipType == 'vap' && Methods.isVideoFile(vipImage)
                  ? CachedVapWidget(
                      isLoop: true,
                      url: vipImage,
                      width: screenWidth,
                      detectError: () {
                        backgroundColor.value = ColorManager.whiteColor;
                      },
                    )
                  : vipType == 'alpha'
                      ? CacheAlphaWidget(
                          url: vipImage,
                          width: screenWidth,
                          isLoop: true,
                          detectError: () {
                            backgroundColor.value = ColorManager.whiteColor;
                          },
                        )
                      : ImageViewWidget(
                          url: vipImage,
                          boxFit: BoxFit.cover,
                          width: screenWidth,
                          heightLoading: 100.h,
                          widthLoading: screenWidth,
                          isRoomProfile: true,
                          isStopForProfileRoom: false,
                          isStopLoadingAndError: false,
                          detectError: () {
                            Methods.printLog('ProfileFrame detectError ');
                            backgroundColor.value = ColorManager.whiteColor;
                          },
                        );

      return Positioned(
        top: ignorePointer ? -150.h : -85.h,
        left: 0,
        right: 0,
        bottom: 0,
        child: ignorePointer ? IgnorePointer(child: frameWidget) : frameWidget,
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (hasProfileFrame && halfImageProfile == false)
          buildProfileFrame(ignorePointer: true),
        ValueListenableBuilder(
            valueListenable: backgroundColor,
            builder: (context, value, child) {
              return Container(
                decoration: BoxDecoration(
                  color: value,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(10.r)),
                ),
                child: Padding(
                  padding: context.paddingOnly(
                    start: 0,
                    top: backgroundColor.value != ColorManager.whiteColor
                        ? halfImageProfile == true
                            ? 35
                            : (hasProfileFrame && halfImageProfile == false)
                                ? 120
                                : 35
                        : 35,
                    end: 0,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () {
                          context.popRoute();
                          Methods().userProfileNavigator(
                            context: context,
                            user_: const UserEntity(),
                            comesFromRoom: true,
                            userId: widget.userData.id.toString(),
                          );
                        },
                        child: UserImage(
                          image: widget.userData.image ?? '',
                          imageSize: 80,
                          frame: widget.userData.frame,
                          frameSize: 125,
                        ),
                      ),
                      10.hBox,
                      GradientTextVip(
                        width: 150.w,
                        isVip: widget.userData.vipColorName != null &&
                            (widget.userData.vipColorName ?? '')
                                .startsWith('#'),
                        text: widget.userData.name ?? '',
                        color: Methods.safeHexColor(
                                widget.userData.vipColorName) ??
                            ColorManager.blackColor,
                        mainAxisAlignment: MainAxisAlignment.start,
                        textAlign: TextAlign.center,
                        textStyle: context.bodyMedium.w500.size(18).colorExt(
                            Methods.safeHexColor(
                                    widget.userData.vipColorName) ??
                                ColorManager.blackColor),
                      ),
                      5.hBox,
                      Row(
                        children: [
                          const Spacer(),
                          if (widget.userData.isCountryHidden != true)
                            if (widget.userData.countryImage != null)
                              ImageViewWidget(
                                url: widget.userData.countryImage ?? "",
                                height: 20.h,
                                width: 25.w,
                                boxFit: BoxFit.cover,
                              ),
                          5.wBox,
                          GenderWidget(
                            age: widget.userData.age ?? 0,
                            gender: widget.userData.gender ?? 0,
                          ),
                          5.wBox,
                          IdWithCopyIcon(
                            userId: widget.userData.uuid ?? '',
                            needCopyIcon: true,
                            isSpecial: (widget.userData.specialId != null &&
                                (widget.userData.specialId ?? '') != ''),
                            specialImg: widget.userData.idImage ?? '',
                            color: widget.userData.imageColorEntity?.color,
                            img: widget.userData.imageColorEntity?.image,
                            mainAxisAlignment: MainAxisAlignment.start,
                            idColor: ColorManager.greyTextColor,
                            idStyle: context.bodyMedium.bold
                                .colorExt(
                                    widget.userData.imageColorEntity?.color !=
                                                null &&
                                            widget.userData.imageColorEntity
                                                    ?.color?.isNotEmpty ==
                                                true
                                        ? Color((int.parse(widget
                                            .userData.imageColorEntity!.color!
                                            .replaceAll('#', '0xff'))))
                                        : ColorManager.black)
                                .copyWith(height: 0.1, fontSize: 11.sp),
                          ),
                          const Spacer(),
                        ],
                      ),
                      3.hBox,
                      BlocBuilder<GetUserBadgesBloc, GetUserBadgesState>(
                        bloc: getUserBadgesBloc,
                        builder: (context, state) {
                          final userBadgesData = [
                            ...state.userBadge?.top ?? [],
                            ...state.userBadge?.regular ?? [],
                          ];
                          return SizedBox(
                            width: MediaQuery.sizeOf(context).width * 0.8,
                            child: Wrap(
                              spacing: 5.w,
                              runSpacing: 3.h,
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                // VIP Container
                                if (widget.userData.vipImage != "")
                                  VipContainer(
                                    vip: widget.userData.vipImage ?? "",
                                    height: 20.h,
                                    width: 38.w,
                                  ),

                                // Sender Level Container
                                if (widget.userData.senderLevelImage != "")
                                  LevelContainer(
                                    image:
                                        widget.userData.senderLevelImage ?? "",
                                  ),

                                // Receiver Level Container
                                if (widget.userData.receiverLevelImage != "")
                                  LevelContainer(
                                    image: widget.userData.receiverLevelImage ??
                                        "",
                                  ),

                                // User badges from BlocBuilder
                                if (userBadgesData.isNotEmpty)
                                  ...userBadgesData.map(
                                    (badgeData) {
                                      return badgeData.imageType == "svga"
                                          ? CacheSvgaWidget(
                                              url: EndPoints.getImage(
                                                  badgeData.image),
                                              boxFit: BoxFit.fill,
                                              height: 22.5.h,
                                              width: 70.h,
                                            )
                                          : ImageViewWidget(
                                              url: EndPoints.getImage(
                                                  badgeData.image),
                                              height: 22.5.h,
                                              width: 70.w,
                                              boxFit: BoxFit.fill,
                                            );
                                    },
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                      5.hBox,
                      Padding(
                        padding: context.paddingSymmetric(horizontal: 20),
                        child: Column(
                          children: [
                            SecondCardRoomProfileBody(
                              userData: widget.userData,
                            ),
                            10.hBox,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (widget.userData.id !=
                                    MyDataModel.getInstance().id)
                                  BlocBuilder<FetchExtraDataBloc,
                                      FetchExtraDataStates>(
                                    bloc: di<FetchExtraDataBloc>(),
                                    builder: (context, state) {
                                      if (state.extraProfileData?.isFollow ==
                                          false) {
                                        return FollowButton(
                                            userData: widget.userData);
                                      } else {
                                        return const SizedBox();
                                      }
                                    },
                                  ),
                                if (widget.userData.id !=
                                    MyDataModel.getInstance().id)
                                  10.wBox,
                                ButtonWidget(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    bottomDailog(
                                      context: context,
                                      barrierColor: ColorManager.transparent,
                                      widget: GiftScreen(
                                        roomData: widget.roomData,
                                        userId: widget.userData.id.toString(),
                                        myDataModel: MyDataModel.getInstance(),
                                        userImage: widget.userData.image ?? '',
                                        userName: widget.userData.name ?? '',
                                        users: null,
                                        isSingleUser: true,
                                        isRoom: true,
                                      ),
                                    );
                                  },
                                  width: 100.w,
                                  backgroundColor: const Color(0xff6E56FF),
                                  paddingButton: context.paddingAll(8),
                                  height: 35.h,
                                  title: Row(
                                    children: [
                                      Image.asset(
                                        AssetsManager.sendGiftRoom,
                                        height: 25.h,
                                      ),
                                      10.wBox,
                                      TextWidget(
                                        StringManager.sendGift.tr(),
                                        style: context.bodyMedium.bold
                                            .colorExt(ColorManager.white),
                                      ),
                                    ],
                                  ),
                                ),
                                (((widget.roomData.ownerId ==
                                                MyDataModel.getInstance().id &&
                                            widget.userData.id !=
                                                MyDataModel.getInstance().id) ||
                                        (widget.userData.id ==
                                            MyDataModel.getInstance().id) ||
                                        ((RoomData.instance.adminsInRoom
                                                    .containsKey(
                                                  MyDataModel.getInstance()
                                                      .id
                                                      .toString(),
                                                ) &&
                                                (RoomData.instance.adminsInRoom
                                                        .containsKey(
                                                      widget.userData.id
                                                          .toString(),
                                                    )) ==
                                                    false) &&
                                            widget.userData.id !=
                                                widget.roomData.ownerId)))
                                    ? Row(
                                        children: [
                                          10.wBox,
                                          BlocConsumer<KickMicrophoneBloc,
                                              KickMicrophoneState>(
                                            bloc: di<KickMicrophoneBloc>(),
                                            listener: (context, state) {
                                              if (state.state.isLoaded) {
                                                ZegoLiveAudioRoomManagers()
                                                    .seatManager
                                                    ?.takeOffSeat(
                                                      ZegoUIKitPrebuiltLiveAudioRoomController()
                                                          .seat
                                                          .getSeatIndexByUserID(
                                                            widget.userData.id
                                                                .toString(),
                                                          ),
                                                      isForce: true,
                                                    );
                                                context.popRoute();
                                              } else if (state.state.isError) {
                                                Methods.showToast(context,
                                                    isError: true,
                                                    message: state.success);
                                              }
                                            },
                                            builder: (context, state) {
                                              return ButtonWidget(
                                                onPressed: () {
                                                  if (widget.userData.id ==
                                                      MyDataModel.getInstance()
                                                          .id) {
                                                    di<OnRoomBloc>().add(
                                                      LeaveMicEvent(
                                                        roomId: RoomData
                                                            .instance
                                                            .room
                                                            .id
                                                            .toString(),
                                                        userId: MyDataModel
                                                                .getInstance()
                                                            .id
                                                            .toString(),
                                                      ),
                                                    );
                                                    Navigator.pop(context);
                                                  } else {
                                                    if (!di<KickMicrophoneBloc>()
                                                        .state
                                                        .state
                                                        .isLoading) {
                                                      di<KickMicrophoneBloc>()
                                                          .add(
                                                        KickMicrophoneEvent(
                                                          roomId: RoomData
                                                              .instance.room.id
                                                              .toString(),
                                                        ),
                                                      );
                                                    }
                                                  }
                                                },
                                                width: 100.w,
                                                height: 35.h,
                                                borderColor: ColorManager.grey
                                                    .withValues(alpha: 0.4),
                                                paddingButton:
                                                    context.paddingAll(9),
                                                backgroundColor:
                                                    ColorManager.white,
                                                isLoading:
                                                    di<KickMicrophoneBloc>()
                                                        .state
                                                        .state
                                                        .isLoading,
                                                cLoadingColor:
                                                    ColorManager.black,
                                                title: Row(
                                                  children: [
                                                    Image.asset(
                                                      AssetsManager.downArrow,
                                                      height: 25.h,
                                                    ),
                                                    10.wBox,
                                                    TextWidget(
                                                      StringManager.leaveSeat
                                                          .tr(),
                                                      style: context
                                                          .bodyMedium.bold
                                                          .colorExt(ColorManager
                                                              .black),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          )
                                        ],
                                      )
                                    : const SizedBox(),
                              ],
                            ),
                            10.hBox,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        if (MyDataModel.getInstance().id != widget.userData.id)
          Positioned(
            right: 15,
            top: (hasProfileFrame && halfImageProfile == false) ? 105.h : 15.h,
            child: ProfilePermissionMenu(
              roomData: widget.roomData,
              halfImageProfile: halfImageProfile,
              userData: widget.userData,
            ),
          ),
        if (hasProfileFrame && halfImageProfile == true)
          buildProfileFrame(ignorePointer: false),
      ],
    );
  }
}
