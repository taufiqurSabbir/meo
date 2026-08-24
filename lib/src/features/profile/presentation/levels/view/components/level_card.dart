part of 'package:general/src/features/profile/presentation/levels/view/level_page.dart';

class LevelCard extends StatelessWidget {
  final bool isSender;
  final Color color;
  final String text;
  final String type;

  const LevelCard({
    super.key,
    required this.type,
    required this.isSender,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LevelBloc, AllLevelsState>(
      bloc: di<LevelBloc>(),
      builder: (context, state) {
        return HandlingDataWidget(
          titleStyle: context.bodyLarge.colorExt(ColorManager.whiteColor),
          reqState: state.userLevelsRequest,
          title: StringManager.noLevels.tr(),
          subTitle: StringManager.noLevelsMsg.tr(),
          onTap: () {
            di<LevelBloc>().add(GetUserLevels());
          },
          child: Stack(
            children: [
              Container(
                clipBehavior: Clip.none,
                padding: context.paddingAll(8),
                margin: context.paddingAll(25),
                width: 370.w,
                height: 180.h,
                decoration: BoxDecoration(
                  borderRadius: 10.radius,
                  border: Border.all(
                    color: ColorManager.white,
                    width: 1,
                  ),
                  color: color.withValues(alpha: (1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        UserImage(
                          image: MyDataModel.getInstance().profile?.image ?? '',
                          borderRadius: 170.radius,
                          imageSize: 60.w,
                          border:
                              Border.all(color: ColorManager.white, width: 2),
                        ),
                        10.wBox,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextWidget(
                              "$text ${StringManager.level(type == 'sender' ? state.userLevels?.level?.senderLevel.toString() ?? '' : type == 'reciever' ? state.userLevels?.level?.reciverLevel.toString() ?? '' : state.userLevels?.chargeLevel?.currentLevel.toString() ?? '')}",
                              style: context.bodyMedium.bold
                                  .size(18)
                                  .colorExt(ColorManager.whiteColor),
                            ),
                            7.hBox,
                            // LinearPercentIndicator(
                            //   barRadius: Radius.circular(10.r),
                            //   animateFromLastPercent: true,
                            //   width: 250.w,
                            //   animation: true,
                            //   padding: context.paddingZero(),
                            //   percent: type == 'sender'
                            //       ? state.userLevels?.level?.senderPer
                            //               ?.toDouble() ??
                            //           0.0
                            //       : type == 'reciever'
                            //           ? state.userLevels?.level?.reciverPer
                            //                   ?.toDouble() ??
                            //               0.0
                            //           : state.userLevels?.chargeLevel
                            //                   ?.currentLevel
                            //                   ?.toDouble() ??
                            //               0.0,
                            //   backgroundColor:
                            //       ColorManager.black.withValues(alpha: (0.3)),
                            //   progressColor: ColorManager.white,
                            // ),
                            LinearPercentIndicator(
                              barRadius: Radius.circular(10.r),
                              animateFromLastPercent: true,
                              width: 250.w,
                              animation: true,
                              padding: context.paddingZero(),
                              percent: type == 'sender'
                                  ? (state.userLevels?.level?.senderPer
                                              ?.toDouble() ??
                                          0.0) /
                                      100
                                  : type == 'reciever'
                                      ? (state.userLevels?.level?.reciverPer
                                                  ?.toDouble() ??
                                              0.0) /
                                          100
                                      : (state.userLevels?.chargeLevel
                                                  ?.currentLevel
                                                  ?.toDouble() ??
                                              0.0) /
                                          100,
                              backgroundColor:
                                  ColorManager.black.withValues(alpha: (0.3)),
                              progressColor: ColorManager.white,
                            ),

                            SizedBox(
                              width: 250.w,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  TextWidget(
                                    type == 'sender'
                                        ? StringManager.level(state
                                                .userLevels?.level?.senderLevel
                                                .toString() ??
                                            '')
                                        : type == 'reciever'
                                            ? StringManager.level(state
                                                    .userLevels
                                                    ?.level
                                                    ?.reciverLevel
                                                    .toString() ??
                                                '')
                                            : StringManager.level(state
                                                    .userLevels
                                                    ?.chargeLevel
                                                    ?.currentLevel
                                                    .toString() ??
                                                ''),
                                    style: context.bodyMedium
                                        .size(15)
                                        .colorExt(ColorManager.whiteColor),
                                  ),
                                  TextWidget(
                                    type == 'sender'
                                        ? StringManager.level(state.userLevels
                                                ?.level?.nextSenderLevel
                                                .toString() ??
                                            '')
                                        : type == 'reciever'
                                            ? StringManager.level(state
                                                    .userLevels
                                                    ?.level
                                                    ?.nextReciverLevel
                                                    .toString() ??
                                                '')
                                            : StringManager.level(state
                                                    .userLevels
                                                    ?.chargeLevel
                                                    ?.nextLevel
                                                    .toString() ??
                                                ''),
                                    style: context.bodyMedium
                                        .size(15)
                                        .colorExt(ColorManager.whiteColor),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    10.hBox,
                    Container(
                      height: 80.h,
                      alignment: Alignment.center,
                      padding: context.paddingAll(10),
                      decoration: BoxDecoration(
                        color: ColorManager.white.withValues(alpha: (0.2)),
                        borderRadius: 12.radius,
                      ),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              height: 80.h,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  TextWidget(
                                    type == 'sender'
                                        ? state.userLevels?.level?.senderNum
                                                .toString() ??
                                            ''
                                        : type == 'reciever'
                                            ? state.userLevels?.level
                                                    ?.reciverNum
                                                    .toString() ??
                                                ''.tr()
                                            : state.userLevels?.chargeLevel
                                                    ?.currentExp
                                                    .toString() ??
                                                ''.tr(),
                                    style: context.bodyMedium.bold
                                        .size(15)
                                        .colorExt(ColorManager.whiteColor),
                                  ),
                                  TextWidget(
                                    StringManager.currentExperienceLevel.tr(),
                                    style: context.bodySmall
                                        .size(12)
                                        .colorExt(ColorManager.whiteColor),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 40.h,
                              width: 1.w,
                              decoration: BoxDecoration(
                                color:
                                    ColorManager.white.withValues(alpha: (0.6)),
                                borderRadius: 5.radius,
                              ),
                            ),
                            SizedBox(
                              height: 80.h,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  TextWidget(
                                    type == 'sender'
                                        ? state.userLevels?.level
                                                ?.remSenderLevel
                                                .toString() ??
                                            ''
                                        : type == 'reciever'
                                            ? state.userLevels?.level
                                                    ?.remReceiverLevel
                                                    .toString() ??
                                                ''.tr()
                                            : state.userLevels?.chargeLevel
                                                    ?.remaining
                                                    .toString() ??
                                                ''.tr(),
                                    style: context.bodyMedium.bold
                                        .size(15)
                                        .colorExt(ColorManager.whiteColor),
                                  ),
                                  TextWidget(
                                    StringManager.nextlevel.tr(),
                                    style: context.bodySmall
                                        .size(12)
                                        .colorExt(ColorManager.whiteColor),
                                  ),
                                ],
                              ),
                            ),
                          ]),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 20,
                right: 30,
                child: Image.asset(
                  state.changeImage
                      ? AssetsManager.coinsVip
                      : AssetsManager.diamondsIcon,
                  width: 130.w,
                  fit: BoxFit.fill,
                  opacity: const AlwaysStoppedAnimation(0.1),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
