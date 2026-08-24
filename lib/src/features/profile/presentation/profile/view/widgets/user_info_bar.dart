part of 'package:general/src/features/profile/presentation/profile/view/profile_screen.dart';

class UserInfoRow extends StatelessWidget {
  final UserEntity user_;

  const UserInfoRow({required this.user_, super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Methods().userProfileNavigator(
        context: context,
        user_: user_,
        userId: user_.id.toString() == MyDataModel.getInstance().id.toString()
            ? null
            : user_.id.toString(),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _UserProfileImage(user: user_),
          10.wBox,
          Expanded(
            child: _UserDetails(
              user: user_,
            ),
          ),
        ],
      ),
    );
  }
}

class _UserProfileImage extends StatelessWidget {
  final UserEntity user;

  const _UserProfileImage({required this.user});

  @override
  Widget build(BuildContext context) {
    return UserImage(
      imageSize: 75.w,
      borderRadius: 60.radius,
      boxFit: BoxFit.cover,
      frame: user.frame ?? '',
      frameSize: 130.w,
      margin: context.paddingOnly(end: 10),
      image: EndPoints.getImage(user.profile?.image ?? ''),
    );
  }
}

class _UserDetails extends StatelessWidget {
  final UserEntity user;
  const _UserDetails({required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        15.hBox,
        _UserNameRow(user: user),
        _UserIDRow(user_: user),
        _UserBadgesRow(user: user),
        _UserBioRow(user: user),
      ],
    );
  }
}

class _UserNameRow extends StatelessWidget {
  final UserEntity user;

  const _UserNameRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => bottomDailog(
            context: context,
            widget: BlocProvider.value(
              value: di<SwitchAccountBloc>(),
              child: const SwitchAccountScreen(),
            ),
          ),
          child: Row(
            children: [
              (() {
                final isVip = user.vip != null &&
                    (user.vip?.colorName ?? '').startsWith('#');
                final vipColor = Methods.safeHexColor(user.vip?.colorName) ??
                    ColorManager.blackColor;

                return FittedBox(
                  child: GradientTextVip(
                    width: 150.w,
                    isVip: isVip,
                    text: '${user.name}',
                    color: vipColor,
                    mainAxisAlignment: MainAxisAlignment.start,
                    textAlign: TextAlign.center,
                    textStyle:
                        context.bodyMedium.w600.size(15).colorExt(vipColor),
                  ),
                );
              }()),
              10.wBox,
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: ColorManager.headerColor,
              ),
            ],
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: () {
            Navigator.pushNamed(context, Routes.addMultiPicture,
                arguments: false);
          },
          child: ImageWidget(
            color: ColorManager.headerColor,
            height: 30.h,
            width: 30.w,
            image: AssetsManager.userProfileIcon,
          ),
        ),
      ],
    );
  }
}

class _UserIDRow extends StatelessWidget {
  final UserEntity user_;

  const _UserIDRow({required this.user_});

  @override
  Widget build(BuildContext context) {
    final String? rawColor = user_.imageColorEntity?.color;
    final bool hasValidColor = rawColor != null &&
        rawColor.trim().isNotEmpty &&
        rawColor.trim().toLowerCase() != 'null';

    final Color resolvedColor = hasValidColor
        ? Color(int.parse(rawColor.replaceAll('#', '0xff')))
        : ColorManager.black;

    return IdWithCopyIcon(
      userId: user_.uuid ?? '',
      needCopyIcon: true,
      isSpecial: (user_.specialId != null),
      specialImg: user_.idImage ?? '',
      color: rawColor,
      img: user_.imageColorEntity?.image,
      mainAxisAlignment: MainAxisAlignment.start,
      idColor: ColorManager.greyTextColor,
      idStyle: context.bodyMedium.w400
          .colorExt(resolvedColor)
          .copyWith(height: 0.1, fontSize: 11.sp),
    );
  }
}

class _UserBadgesRow extends StatelessWidget {
  final UserEntity user;

  const _UserBadgesRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetUserBadgesBloc, GetUserBadgesState>(
      bloc: di<GetUserBadgesBloc>(),
      builder: (context, state) {
        final userBadgesData = state.userBadge?.top ?? [];

        return SizedBox(
          width: MediaQuery.sizeOf(context).width * 0.8,
          child: Wrap(
            spacing: 5.w,
            runSpacing: 3.h,
            alignment: WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (user.country?.photo != null && user.isCountryHidden == false)
                ImageViewWidget(
                  url: user.country?.photo ?? "",
                  height: 22.h,
                  width: 20.w,
                ),

              // VIP Container
              if (user.vip != null && user.vip?.level != 0)
                VipContainer(
                  vip: user.vip!.img1 ?? '',
                  width: 35.w,
                  boxFit: BoxFit.contain,
                ),

              if ((user.level?.senderImage ?? '').isNotEmpty)
                LevelContainer(
                  boxFit: BoxFit.contain,
                  level: user.level?.senderLevel ?? 1,
                  image: user.level?.senderImage ?? "",
                ),

              if ((user.level?.receiverImage ?? '').isNotEmpty)
                LevelContainer(
                  boxFit: BoxFit.contain,
                  level: user.level?.reciverLevel ?? 1,
                  image: user.level?.receiverImage ?? "",
                ),

              // User badges from BlocBuilder
              if (userBadgesData.isNotEmpty)
                ...userBadgesData.map(
                  (badgeData) {
                    return badgeData.imageType == "svga"
                        ? CacheSvgaWidget(
                            url: EndPoints.getImage(badgeData.image),
                            boxFit: BoxFit.fill,
                            height: 22.5.h,
                            width: 70.h,
                          )
                        : ImageViewWidget(
                            url: EndPoints.getImage(badgeData.image),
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
    );
  }
}

class _UserBioRow extends StatelessWidget {
  final UserEntity user;

  const _UserBioRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.edit, size: 10, color: ColorManager.greyColor),
        3.wBox,
        ConstrainedBox(
          constraints: BoxConstraints(minWidth: 50.w, maxWidth: 160.w),
          child: TextWidget(
            user.bio?.isEmpty == true
                ? StringManager.bio.tr()
                : (user.bio ?? ""),
            overflow: TextOverflow.ellipsis,
            style: context.bodyMedium
                .size(10)
                .bold
                .colorExt(ColorManager.greyTextColor),
          ),
        ),
      ],
    );
  }
}
