part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';

class _AppBarBody extends StatelessWidget {
  final UserEntity? data_;
  final bool isMyProfile;
  final bool showTitle;
  final FetchUserDataBloc bloc;
  final UserBadgesBloc userBadgesBloc;
  final GetUserBadgesBloc getUserBadgesBloc;
  final CpProfileBloc cpProfileBloc;
  final GetUserRoomsBloc getUserRoomsBloc;
  final bool comesFromRoom;

  const _AppBarBody({
    required this.bloc,
    required this.data_,
    required this.isMyProfile,
    required this.showTitle,
    required this.userBadgesBloc,
    required this.cpProfileBloc,
    required this.comesFromRoom,
    required this.getUserRoomsBloc,
    required this.getUserBadgesBloc,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      elevation: 0,
      automaticallyImplyLeading: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      backgroundColor: ColorManager.white,
      expandedHeight: ScreenUtil().screenHeight * 0.420,
      actions: actions(context),
      flexibleSpace: _flexSpace(context),
    );
  }

  List<Widget> actions(BuildContext context) {
    return isMyProfile
        ? [
            IconButton.filled(
              onPressed: () {
                if (comesFromRoom) {
                  if (RoomData.instance.room.id == null ||
                      RoomData.instance.room.id == 0) {
                    Navigator.popUntil(
                      context,
                      (route) {
                        return route.settings.name == Routes.layout;
                      },
                    );
                  } else {
                    context.popRoute();
                  }
                } else {
                  context.popRoute();
                }
              },
              style: TextButton.styleFrom(
                padding: context.paddingZero(),
                backgroundColor: ColorManager.transparent,
              ),
              icon: Icon(
                Icons.arrow_back_ios,
                size: 20.h,
                color: showTitle ? ColorManager.black : ColorManager.white,
              ),
            ),
            const Spacer(),
            IconButton.filled(
              onPressed: () async {
                try {
                  final String dynamicLink =
                      await DynamicLinkHandler.instance.createDynamicLink(
                    data_?.id.toString() ?? "",
                    'profile',
                  );

                  await Share.share(
                    dynamicLink,
                  );
                } catch (error) {
                  Methods.showToast(
                    context,
                    message: StringManager.unableToShare.tr(),
                    isError: true,
                  );
                }
              },
              style: TextButton.styleFrom(
                padding: context.paddingZero(),
                backgroundColor: ColorManager.transparent,
              ),
              icon: Icon(
                Icons.share,
                size: 25.h,
                color: showTitle ? ColorManager.black : ColorManager.white,
              ),
            ),
            IconButton.filled(
              onPressed: () {
                Navigator.pushNamed(context, Routes.addMultiPicture,
                    arguments: true);
              },
              style: TextButton.styleFrom(
                padding: context.paddingZero(),
                backgroundColor: ColorManager.transparent,
              ),
              icon: ImageWidget(
                image: AssetsManager.editMyProfile,
                height: 25.h,
                width: 25.w,
                color: showTitle ? ColorManager.black : ColorManager.white,
              ),
            ),
          ]
        : [
            IconButton.filled(
              onPressed: () {
                if (comesFromRoom) {
                  if (RoomData.instance.room.id == null ||
                      RoomData.instance.room.id == 0) {
                    Navigator.popUntil(
                      context,
                      (route) {
                        return route.settings.name == Routes.layout;
                      },
                    );
                  } else {
                    context.popRoute();
                  }
                } else {
                  context.popRoute();
                }
              },
              style: TextButton.styleFrom(
                padding: context.paddingZero(),
                backgroundColor: ColorManager.transparent,
              ),
              icon: Icon(
                Icons.arrow_back_ios,
                size: 20.h,
                color: showTitle ? ColorManager.black : ColorManager.white,
              ),
            ),
            const Spacer(),
            IconButton.filled(
              onPressed: () async {
                try {
                  final String dynamicLink =
                      await DynamicLinkHandler.instance.createDynamicLink(
                    data_?.id.toString() ?? "",
                    'profile',
                  );

                  await Share.share(
                    dynamicLink,
                  );
                } catch (error) {
                  Methods.showToast(
                    context,
                    message: StringManager.unableToShare.tr(),
                    isError: true,
                  );
                }
              },
              style: TextButton.styleFrom(
                padding: context.paddingZero(),
                backgroundColor: ColorManager.transparent,
              ),
              icon: Icon(
                Icons.share,
                size: 25.h,
                color: showTitle ? ColorManager.black : ColorManager.white,
              ),
            ),
            IconButton.filled(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AnimatedDialog(
                    isHideConfirm: true,
                    isUpdateDialog: false,
                    titleDivider: false,
                    showIcon: false,
                    radius: 5,
                    horizontalPadding: 50,
                    contentPadding: context.paddingZero(),
                    child: Column(
                      children: [
                        InkWell(
                          child: SizedBox(
                            width: double.infinity,
                            height: 50.h,
                            child: Center(
                              child: TextWidget(
                                StringManager.report.tr(),
                                style: context.bodyMedium
                                    .size(16)
                                    .colorExt(ColorManager.blackColor),
                              ),
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReportDialogForUsers(
                                  userId: '${data_?.id ?? 0}',
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(
                          height: 0.5,
                          color: ColorManager.grey2,
                          thickness: 0.5,
                        ),
                        InkWell(
                          child: SizedBox(
                            width: double.infinity,
                            height: 50.h,
                            child: Center(
                              child: TextWidget(
                                StringManager.addToBlacklist.tr(),
                                style: context.bodyMedium
                                    .size(16)
                                    .colorExt(ColorManager.blackColor),
                              ),
                            ),
                          ),
                          onTap: () {
                            if (data_?.hasAntiBan ?? false) {
                              Methods.showToast(
                                context,
                                message: StringManager.userHasAntiBan.tr(),
                                isError: true,
                              );
                              return;
                            }
                            di<AddOrRemoveBlock>().add(
                              AddBlockListEvent(
                                userId: '${data_?.id ?? 0}',
                                context,
                              ),
                            );
                            Navigator.pop(context);
                            di<SearchBloc>()
                                .add(const SearchEvent(keyWord: ''));
                          },
                        ),
                        const Divider(
                          height: 0.5,
                          color: ColorManager.grey2,
                          thickness: 0.5,
                        ),
                        BlocBuilder<GetUserRoomsBloc, GetUserRoomsState>(
                          bloc: getUserRoomsBloc,
                          builder: (context, state) {
                            if (state.userRoomsModel?.nowRoom?.id != 0) {
                              return InkWell(
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 50.h,
                                  child: Center(
                                    child: TextWidget(
                                      StringManager.find.tr(),
                                      style: context.bodyMedium
                                          .size(16)
                                          .colorExt(ColorManager.blackColor),
                                    ),
                                  ),
                                ),
                                onTap: () {
                                  Methods().checkIfRoomHasPassword(
                                    context: context,
                                    isLive: state.userRoomsModel?.nowRoom
                                            ?.streamType !=
                                        "audio",
                                    roomData: RoomEntity(
                                      passwordStatus: state.userRoomsModel
                                              ?.nowRoom?.passwordStatus ??
                                          false,
                                      ownerId: state
                                          .userRoomsModel?.nowRoom?.ownerId,
                                      id: state.userRoomsModel?.nowRoom?.id,
                                      name: state.userRoomsModel?.nowRoom?.name,
                                      cover:
                                          state.userRoomsModel?.nowRoom?.cover,
                                      roomBackground: state.userRoomsModel
                                          ?.nowRoom?.roomBackground,
                                      mode: state.userRoomsModel?.nowRoom?.mode
                                          .toString(),
                                      giftPrice: state
                                          .userRoomsModel?.nowRoom?.giftPrice,
                                    ),
                                  );
                                },
                              );
                            } else {
                              return const SizedBox();
                            }
                          },
                        ),
                        const Divider(
                          height: 0.5,
                          color: ColorManager.grey2,
                          thickness: 0.5,
                        ),
                        BlocBuilder<GetUserRoomsBloc, GetUserRoomsState>(
                          bloc: getUserRoomsBloc,
                          builder: (context, state) {
                            if (state.userRoomsModel?.audio?.id != 0) {
                              return InkWell(
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 50.h,
                                  child: Center(
                                    child: TextWidget(
                                      StringManager.userAudioRoom.tr(),
                                      style: context.bodyMedium
                                          .size(16)
                                          .colorExt(ColorManager.blackColor),
                                    ),
                                  ),
                                ),
                                onTap: () {
                                  Methods().checkIfRoomHasPassword(
                                    context: context,
                                    isLive: false,
                                    roomData: RoomEntity(
                                      passwordStatus: state.userRoomsModel
                                              ?.audio?.passwordStatus ??
                                          false,
                                      ownerId:
                                          state.userRoomsModel?.audio?.ownerId,
                                      id: state.userRoomsModel?.audio?.id,
                                      name: state.userRoomsModel?.audio?.name,
                                      cover: state.userRoomsModel?.audio?.cover,
                                      roomBackground: state.userRoomsModel
                                          ?.audio?.roomBackground,
                                      mode: state.userRoomsModel?.audio?.mode
                                          .toString(),
                                      giftPrice: state
                                          .userRoomsModel?.audio?.giftPrice,
                                    ),
                                  );
                                },
                              );
                            } else {
                              return const SizedBox();
                            }
                          },
                        ),
                        const Divider(
                          height: 0.5,
                          color: ColorManager.grey2,
                          thickness: 0.5,
                        ),
                        BlocBuilder<GetUserRoomsBloc, GetUserRoomsState>(
                          bloc: getUserRoomsBloc,
                          builder: (context, state) {
                            if (state.userRoomsModel?.live?.id != 0 &&
                                ConstantsManager.isShowLive) {
                              return InkWell(
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 50.h,
                                  child: Center(
                                    child: TextWidget(
                                      StringManager.userLiveRoom.tr(),
                                      style: context.bodyMedium
                                          .size(16)
                                          .colorExt(ColorManager.blackColor),
                                    ),
                                  ),
                                ),
                                onTap: () {
                                  Methods().checkIfRoomHasPassword(
                                    context: context,
                                    isLive: true,
                                    roomData: RoomEntity(
                                      passwordStatus: state.userRoomsModel?.live
                                              ?.passwordStatus ??
                                          false,
                                      ownerId:
                                          state.userRoomsModel?.live?.ownerId,
                                      id: state.userRoomsModel?.live?.id,
                                      name:
                                          state.userRoomsModel?.live?.ownerName,
                                      cover: state
                                          .userRoomsModel?.live?.ownerImage,
                                      roomBackground: state
                                          .userRoomsModel?.live?.roomBackground,
                                      mode: state.userRoomsModel?.live?.mode
                                          .toString(),
                                      giftPrice:
                                          state.userRoomsModel?.live?.giftPrice,
                                    ),
                                  );
                                },
                              );
                            } else {
                              return const SizedBox();
                            }
                          },
                        ),
                        const Divider(
                          height: 0.5,
                          color: ColorManager.grey2,
                          thickness: 0.5,
                        ),
                        InkWell(
                          child: SizedBox(
                            width: double.infinity,
                            height: 50.h,
                            child: Center(
                              child: TextWidget(
                                StringManager.cancel.tr(),
                                style: context.bodyMedium
                                    .size(16)
                                    .colorExt(ColorManager.greyTextColor),
                              ),
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
              style: TextButton.styleFrom(
                padding: context.paddingZero(),
                backgroundColor: ColorManager.transparent,
              ),
              icon: Icon(
                Icons.more_horiz,
                size: 25.h,
                color: showTitle ? ColorManager.black : ColorManager.white,
              ),
            ),
          ];
  }

  Widget _flexSpace(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bloc.add(ShowTitleEvent(constraints.maxHeight < 150.h));
        return FlexibleSpaceBar(
          centerTitle: true,
          title: showTitle
              ? ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 200.w, minWidth: 20.w),
                  child: TextWidget(
                    data_?.name ?? '',
                    overflow: TextOverflow.ellipsis,
                    style: context.bodyLarge.w600.copyWith(
                      fontSize: 16.sp,
                      height: 1.2,
                      color: ColorManager.lightDarkText,
                    ),
                  ),
                )
              : const TextWidget(''),
          background: Stack(
            alignment: Alignment.bottomLeft,
            children: [
              SizedBox(
                width: double.infinity,
                height: ScreenUtil().screenHeight,
                child: IgnorePointer(
                  ignoring: true,
                  child: UserImagesCarousel(
                    userData: data_ ?? const UserEntity(),
                  ),
                ),
              ),
              Padding(
                padding: context.paddingSymmetric(horizontal: 10, vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          BlocBuilder<CpProfileBloc, CpProfileStates>(
                            bloc: cpProfileBloc,
                            builder: (context, state) {
                              return Row(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      bottomDailog(
                                        context: context,
                                        widget: Scaffold(
                                          backgroundColor: ColorManager.black,
                                          appBar: const AppBarWidget(
                                            iconColor: Colors.grey,
                                            backgroundColor: ColorManager.black,
                                            title: '',
                                          ),
                                          body: InteractiveViewer(
                                            child: Container(
                                              height: MediaQuery.sizeOf(context)
                                                  .height,
                                              width: MediaQuery.sizeOf(context)
                                                  .width,
                                              padding: context.paddingAll(10),
                                              child: ImageViewWidget(
                                                url: EndPoints.getImage(
                                                    data_?.profile?.image ?? ''),
                                                height: MediaQuery.sizeOf(context)
                                                    .height,
                                                width: MediaQuery.sizeOf(context)
                                                    .width,
                                                boxFit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: context.paddingOnly(
                                        start: 20,
                                      ),
                                      child: (data_?.frame ?? '') != ''
                                          ? UserImage(
                                              image: data_?.profile?.image ?? '',
                                              imageSize: 50.h,
                                              frameSize: data_?.frame != null &&
                                                      data_?.frame != ''
                                                  ? 100.w
                                                  : 100.r,
                                              frame: data_?.frame ?? '',
                                              boxFit: BoxFit.cover,
                                              borderRadius: 60.radius,
                                            )
                                          : CircleAvatar(
                                              radius: 37.r,
                                              backgroundColor: Colors.white,
                                              child: UserImage(
                                                image:
                                                    data_?.profile?.image ?? '',
                                                imageSize: 70.h,
                                                frameSize: data_?.frame != null &&
                                                        data_?.frame != ''
                                                    ? 85.w
                                                    : 80.r,
                                                frame: data_?.frame ?? '',
                                                boxFit: BoxFit.cover,
                                                borderRadius: 60.radius,
                                              ),
                                            ),
                                    ),
                                  ),
                                  if (state.data?.mainCp != null) ...{
                                    15.wBox,
                                    ShowSVGA(
                                      svgaAssetPath: AssetsManager.cpLoveIcon,
                                      fit: BoxFit.cover,
                                      height: 45.w,
                                      width: 45.w,
                                    ),
                                    15.wBox,
                                    InkWell(
                                      onTap: () {
                                        Navigator.pop(context);
                                        Methods().userProfileNavigator(
                                          context: context,
                                          userId:
                                              '${state.data?.mainCp?.user?.id}',
                                        );
                                      },
                                      child: (state.data?.mainCp?.user?.frame ??
                                                  '') !=
                                              ''
                                          ? UserImage(
                                              image: state.data?.mainCp?.user
                                                      ?.image ??
                                                  '',
                                              imageSize: 50.h,
                                              frameSize: state.data?.mainCp?.user
                                                              ?.frame !=
                                                          null &&
                                                      state.data?.mainCp?.user
                                                              ?.frame !=
                                                          ''
                                                  ? 100.w
                                                  : 100.r,
                                              frame: state.data?.mainCp?.user
                                                      ?.frame ??
                                                  '',
                                              boxFit: BoxFit.cover,
                                              borderRadius: 60.radius,
                                            )
                                          : CircleAvatar(
                                              radius: 37.r,
                                              backgroundColor: Colors.white,
                                              child: UserImage(
                                                image: state.data?.mainCp?.user
                                                        ?.image ??
                                                    '',
                                                imageSize: 70.h,
                                                frameSize: state.data?.mainCp
                                                                ?.user?.frame !=
                                                            null &&
                                                        state.data?.mainCp?.user
                                                                ?.frame !=
                                                            ''
                                                    ? 85.w
                                                    : 80.r,
                                                frame: state.data?.mainCp?.user
                                                        ?.frame ??
                                                    '',
                                                boxFit: BoxFit.cover,
                                                borderRadius: 60.radius,
                                              ),
                                            ),
                                    ),
                                  }
                                ],
                              );
                            },
                          ),
                          10.hBox,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      (() {
                                        final String? colorCode =
                                            data_?.vip?.colorName;
                                        final bool hasValidColor =
                                            colorCode != null &&
                                                colorCode.trim().isNotEmpty &&
                                                colorCode.trim().toLowerCase() !=
                                                    'null';
                      
                                        final Color resolvedColor = hasValidColor
                                            ? Color(int.parse(colorCode
                                                .replaceAll('#', '0xff')))
                                            : ColorManager.white;
                      
                                        return ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxWidth: 230.w,
                                            minWidth: 1.w,
                                          ),
                                          child: GradientTextVip(
                                            isVip: hasValidColor,
                                            text: '${data_?.name}',
                                            color: resolvedColor,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            textAlign: TextAlign.center,
                                            textStyle: context.bodyMedium.w600
                                                .size(16)
                                                .colorExt(resolvedColor),
                                          ),
                                        );
                                      }()),
                                      10.wBox,
                                      GenderWidget(
                                        age: data_?.profile?.age ?? 0,
                                        gender: data_?.profile?.gender ?? 0,
                                      ),
                                    ],
                                  ),
                                  15.hBox,
                                  Row(
                                    children: [
                                      if (data_?.isCountryHidden != true &&
                                          !isMyProfile)
                                        ((data_?.country?.id ?? '') != '')
                                            ? Row(
                                                children: [
                                                  ImageViewWidget(
                                                    url: EndPoints.getImage(
                                                        '${data_?.country?.photo}'),
                                                    height: 15,
                                                    width: 22,
                                                    boxFit: BoxFit.cover,
                                                  ),
                                                  5.wBox,
                                                  TextWidget(
                                                    '${data_?.country?.nameEn?.toUpperCase()}',
                                                    style: context.bodyMedium.w400
                                                        .colorExt(
                                                          ColorManager.white,
                                                        )
                                                        .copyWith(
                                                            height: 0.5,
                                                            fontSize: 11.sp),
                                                  )
                                                ],
                                              )
                                            : const SizedBox(),
                                      10.wBox,
                                      (() {
                                        final String? rawColor =
                                            data_?.imageColorEntity?.color;
                                        final bool hasValidColor =
                                            rawColor != null &&
                                                rawColor.trim().isNotEmpty &&
                                                rawColor.trim().toLowerCase() !=
                                                    'null';
                      
                                        final Color resolvedColor = hasValidColor
                                            ? Color(int.parse(
                                                rawColor.replaceAll('#', '0xff')))
                                            : ColorManager.white;
                      
                                        return SizedBox(
                                          height: 15.h,
                                          child: IdWithCopyIcon(
                                            needCopyIcon: true,
                                            isSpecial: data_?.specialId != null,
                                            specialImg: data_?.idImage ?? '',
                                            color: rawColor,
                                            img: data_?.imageColorEntity?.image,
                                            idStyle: context.bodyMedium.bold
                                                .colorExt(resolvedColor)
                                                .copyWith(
                                                    height: 0.1, fontSize: 11.sp),
                                            userId: data_?.uuid ?? '',
                                          ),
                                        );
                                      }()),
                                    ],
                                  ),
                                  10.hBox,
                                  BlocBuilder<GetUserBadgesBloc,
                                      GetUserBadgesState>(
                                    bloc: getUserBadgesBloc,
                                    builder: (context, state) {
                                      final userBadgesData =
                                          state.userBadge?.top ?? [];
                      
                                      return SizedBox(
                                        width: ScreenUtil().screenWidth * 0.9,
                                        child: Wrap(
                                          spacing: 3.w,
                                          runSpacing: 3.h,
                                          alignment: WrapAlignment.start,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            // Country photo
                                            if (data_?.country?.photo != null &&
                                                isMyProfile)
                                              ImageViewWidget(
                                                url: data_?.country?.photo ?? "",
                                                height: 22.h,
                                                width: 20.w,
                                              ),
                      
                                            // VIP image
                                            if (data_?.vip?.img1 != "")
                                              Container(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(20.r),
                                                ),
                                                child: ImageViewWidget(
                                                  url: data_?.vip?.img1 ?? "",
                                                  width: 35.w,
                                                  height: 17.h,
                                                  boxFit: BoxFit.fill,
                                                  radius: 20,
                                                ),
                                              ),
                      
                                            // Sender level
                                            if ((data_?.level?.senderLevel ??
                                                    '') !=
                                                '')
                                              Container(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(20.r),
                                                ),
                                                child: LevelContainer(
                                                  image:
                                                      data_?.level?.senderImage ??
                                                          "",
                                                  boxFit: BoxFit.contain,
                                                ),
                                              ),
                      
                                            // Receiver level
                                            if ((data_?.level?.reciverLevel ??
                                                    '') !=
                                                '')
                                              LevelContainer(
                                                image:
                                                    data_?.level?.receiverImage ??
                                                        "",
                                                boxFit: BoxFit.contain,
                                              ),
                      
                                            // User badges from BlocBuilder
                                            if (userBadgesData.isNotEmpty)
                                              ...userBadgesData.map(
                                                (badgeData) {
                                                  return badgeData.imageType ==
                                                          "svga"
                                                      ? CacheSvgaWidget(
                                                          url: EndPoints.getImage(
                                                            badgeData.image,
                                                          ),
                                                          boxFit: BoxFit.fill,
                                                          height: 22.5.h,
                                                          width: 60.w,
                                                        )
                                                      : ImageViewWidget(
                                                          url: EndPoints.getImage(
                                                            badgeData.image,
                                                          ),
                                                          width: 60.w,
                                                          height: 22.5.h,
                                                          boxFit: BoxFit.fill,
                                                        );
                                                },
                                              ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  6.hBox,
                                  if (data_?.onlineTime != "")
                                    SizedBox(
                                      height: 20.h,
                                      child: LastTimeBody(
                                        title:
                                            "${StringManager.lastActive.tr()}${data_?.onlineTime!}",
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          15.hBox,
                          BlocBuilder<UserBadgesBloc, UserBadgesState>(
                            bloc: userBadgesBloc,
                            builder: (context, state) {
                              return SizedBox(
                                height: state.userBadge == null ||
                                        state.userBadge?.isEmpty == true
                                    ? 40.h
                                    : 40.h,
                                width: ScreenUtil().screenWidth * 0.7,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  itemCount: state.userBadge?.length ?? 0,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding:
                                          context.paddingSymmetric(horizontal: 3),
                                      child: (state.userBadge?[index].image ?? '')
                                              .contains('.svga')
                                          ? CacheSvgaWidget(
                                              url: EndPoints.getImage(
                                                  state.userBadge?[index].image),
                                              boxFit: BoxFit.fill,
                                              height: 40.h,
                                              width: 40.h,
                                            )
                                          : ImageViewWidget(
                                              width: 40.w,
                                              height: 40.h,
                                              url:
                                                  state.userBadge?[index].image ??
                                                      '',
                                              radius: 4.r,
                                            ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    if (data_?.vip != null && data_?.vip?.level != 0) ...[
                      // const Spacer(),
                      (data_?.vip?.oldImage ?? '').contains('.svga')
                          ? CacheSvgaWidget(
                              url: EndPoints.getImage(
                                  data_?.vip?.oldImage ?? ''),
                              boxFit: BoxFit.cover,
                              height: 60.h,
                              width: 60.h,
                            )
                          : ImageViewWidget(
                              url: EndPoints.getImage(
                                  data_?.vip?.oldImage ?? ""),
                              width: 60.w,
                              height: 60.w,
                              boxFit: BoxFit.cover,
                            ),
                    ]
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
