part of 'package:general/src/features/setting/presentation/settings_screen.dart';

class SwitchUserInfoRow extends StatelessWidget {
  final dynamic user_;
  final bool isSwitch;

  const SwitchUserInfoRow({
    required this.user_,
    super.key,
    required this.isSwitch,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isSwitch
          ? () {
              if (LayoutPage.isKeepInRoom.value == true) {
                Methods.showToast(context,
                    message: StringManager.exitRoomFirst, isError: true);
              } else {
                di<SwitchAccountBloc>().add(
                  SwitchAccountEvent(
                    SwitchAccountParam(
                      id: user_?.id.toString() ?? "",
                      key: user_?.key ?? "",
                      name: user_?.name ?? "",
                    ),
                  ),
                );
              }
            }
          : () {},
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _UserProfileImage(user: user_),
          10.wBox,
          Expanded(child: _UserDetails(user: user_)),
          if (!isSwitch)
            Image.asset(
              scale: 8,
              AssetsManager.acceptIcon,
            ),
        ],
      ),
    );
  }
}

class _UserProfileImage extends StatelessWidget {
  final dynamic user;

  const _UserProfileImage({required this.user});

  @override
  Widget build(BuildContext context) {
    return UserImage(
      imageSize: 40.h,
      frame: user?.frame,
      borderRadius: 60.radius,
      boxFit: BoxFit.cover,
      frameSize: 80.w,
      margin: context.paddingOnly(end: 10),
      image: EndPoints.getImage(user?.image ?? ''),
    );
  }
}

class _UserDetails extends StatelessWidget {
  final dynamic user;

  const _UserDetails({required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        15.hBox,
        UserNameRow(user: user),
        UserIDRow(user: user),
        _UserBadgesRow(user: user),
      ],
    );
  }
}

class UserNameRow extends StatelessWidget {
  final dynamic user;

  const UserNameRow({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final name = user.name;
    final colorName = (user.vip is VipEntity) ? user.vip.coloredName : '';
    final vipColor = Methods.safeHexColor(colorName) ?? ColorManager.blackColor;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        FittedBox(
          child: Text(
            name,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: vipColor,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Spacer(),
      ],
    );
  }
}

class UserIDRow extends StatelessWidget {
  final dynamic user;

  const UserIDRow({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final uuid = user.uuid ?? '';
    final isSpecial = user.specialId != null && user.specialId != 0;
    final specialImg = user.specialIdImage ?? '';
    final imageColor = user.imageColor.image ?? '';

    String colorStr;
    try {
      colorStr = (user.imageColor != null && user.imageColor is String)
          ? user.imageColor as String
          : '';
    } catch (_) {
      colorStr = '';
    }

    final idColor = colorStr.isNotEmpty
        ? Color(int.parse(colorStr.replaceAll('#', '0xff')))
        : Colors.black;

    return Row(
      children: [
        IdWithCopyIcon(
          userId: '$uuid',
          img: imageColor,
          color: colorStr,
          idColor: idColor,
          isSpecial: isSpecial,
          specialImg: specialImg,
          needCopyIcon: true,
        ),
      ],
    );
  }
}

class _UserBadgesRow extends StatelessWidget {
  final dynamic user;

  const _UserBadgesRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      child: Row(
        children: [
          if (user?.vip != null && user.vip.level != 0)
            VipContainer(
              vip: user?.vip.img ?? '',
              width: 35.w,
              boxFit: BoxFit.contain,
            ),
          5.wBox,
          if ((user.level.senderImg ?? '').isNotEmpty)
            LevelContainer(
              boxFit: BoxFit.contain,
              level: user.senderLevel,
              image: user.level.senderImg,
            ),
          5.wBox,
          if ((user.level.receiverImg ?? '').isNotEmpty)
            LevelContainer(
              boxFit: BoxFit.contain,
              level: user.receivedLevel,
              image: user.level.receiverImg,
            ),
        ],
      ),
    );
  }
}
