import 'dart:math';

import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/core/widgets/custom_progress_indicator.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/room/presentation/super_bomb/bloc/get_super_bombs_bloc/get_super_bombs_bloc.dart';
import 'package:general/src/features/room/room.dart';

import '../../../domain/entities/super_bomb_entity.dart';

class SuperBombDialog extends StatefulWidget {
  const SuperBombDialog({super.key});

  @override
  State<SuperBombDialog> createState() => _SuperBombDialogState();
}

class _SuperBombDialogState extends State<SuperBombDialog> {
  static List<String> get bomLevels => [
        AssetsManager.bomLv1,
        AssetsManager.bomLv2,
        AssetsManager.bomLv3,
        AssetsManager.bomLv4,
        AssetsManager.bomLv5,
      ];

  @override
  void initState() {
    di<GetSuperBombsBloc>()
        .add(GetSuperBombsEvent(RoomData.instance.room.id.toString()));
    super.initState();
  }

  Widget _buildGiftWidget(String type, String gift) {
    switch (type) {
      case "svga":
        return CacheSvgaWidget(url: gift);
      default:
        return ImageViewWidget(
          url: gift,
          boxFit: BoxFit.contain,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetSuperBombsBloc, GetSuperBombsState>(
      bloc: di<GetSuperBombsBloc>(),
      builder: (context, state) {
        SuperBombDataEntity item = const SuperBombDataEntity(
          id: 0,
          level: 0,
          minTarget: 0,
          rewards: [],
          roomBooms: [],
          target: 0,
        );

        if (state.state.isLoaded) {
          final list = state.data?.data ?? [];

          if (list.isNotEmpty &&
              state.selectedIndex >= 0 &&
              state.selectedIndex < list.length) {
            item = list[state.selectedIndex];
          }
        }
        return HandlingDataWidget(
          reqState: state.state,
          title: '',
          subTitle: '',
          needLoadingWidget: false,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              if (ConstantsManager.isWakaChatApp)
                Container(
                  height: ScreenUtil().screenHeight / 1.5,
                  width: ScreenUtil().screenWidth,
                  color: Colors.transparent,
                ),
              Positioned(
                bottom: 0,
                child: Container(
                  height: ScreenUtil().screenHeight / 1.75,
                  width: ScreenUtil().screenWidth,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(
                        ConstantsManager.isWakaChatApp
                            ? AssetsManager.bombBackGroundWaka
                            : AssetsManager.bombBackGround,
                      ),
                      fit: BoxFit.fill,
                    ),
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(16.r),
                      topLeft: Radius.circular(16.r),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Title Row
                      if (!ConstantsManager.isWakaChatApp)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12.0, vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(width: 20),
                              6.0.wBox,
                              TextWidget(
                                StringManager.superBomb.tr(),
                                style: context.bodyLarge
                                    .colorExt(ColorManager.white)
                                    .size(15)
                                    .bold,
                              ),
                              6.0.wBox,
                              GestureDetector(
                                onTap: () {
                                  di<GetSuperBombsBloc>()
                                      .add(GetSuperBoomRulesEvent());
                                  Navigator.pushNamed(
                                      context, Routes.superBoomRulesScreen);
                                },
                                child: Icon(
                                  Icons.help_outline,
                                  color: ColorManager.white.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),

                      if (ConstantsManager.isWakaChatApp)
                        SizedBox(height: 15.h),

                      Stack(
                        children: [
                          ShowSVGA(
                            svgaAssetPath: bomLevels[0],
                            height: 110.h,
                            width: 110.w,
                          ),
                          ShowSVGA(
                            svgaAssetPath: getBomImage(
                              (state.data?.data.isNotEmpty ?? false)
                                  ? (((item.roomBooms.isNotEmpty)
                                              ? double.parse(
                                                    item.roomBooms[0]
                                                        .totalGiftsValue
                                                        .toString(),
                                                  ) -
                                                  double.parse(
                                                    item.minTarget.toString(),
                                                  )
                                              : 0) /
                                          ((item.target) - (item.minTarget)) *
                                          100)
                                      .toString()
                                  : '0',
                            ),
                            height: 110.h,
                            width: 110.w,
                          ),
                        ],
                      ),

                      10.hBox,

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(bomLevels.length, (index) {
                            final isActive = index == state.selectedIndex;
                            return InkWell(
                              onTap: () {
                                di<GetSuperBombsBloc>()
                                    .add(SelectSuperBomb(index));
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Row(
                                  children: [
                                    Column(
                                      children: [
                                        Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            ShowSVGA(
                                              svgaAssetPath: bomLevels[index],
                                              height: 50.h,
                                              width: 50.w,
                                            ),
                                            ShowSVGA(
                                              svgaAssetPath:
                                                  AssetsManager.bom100,
                                              height: 50.h,
                                              width: 50.w,
                                            ),
                                          ],
                                        ),
                                        4.hBox,
                                        Container(
                                          padding: context.paddingSymmetric(
                                              horizontal: 8, vertical: 3.0),
                                          decoration: BoxDecoration(
                                            borderRadius: 10.radius,
                                            border: Border.all(
                                              color: isActive
                                                  ? ColorManager.yellow
                                                  : ColorManager.transparent,
                                            ),
                                          ),
                                          child: Text(
                                            "LV.${index + 1}",
                                            style: context.bodySmall
                                                .colorExt(isActive
                                                    ? ColorManager.yellow
                                                    : ColorManager.white)
                                                .size(10),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (index != 4)
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        size: 12,
                                        color:
                                            ColorManager.white.withOpacity(0.5),
                                      )
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),

                      5.hBox,
                      if (ConstantsManager.isWakaChatApp &&
                          (item.roomBooms.isNotEmpty))
                        Padding(
                          padding: context.paddingSymmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Text(
                                "${(item.target)}/",
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  color: ColorManager.white,
                                  fontSize: 15.sp,
                                ),
                              ),
                              Text(
                                () {
                                  final target = state.data
                                          ?.data[state.selectedIndex].target ??
                                      0;
                                  final total = double.tryParse(
                                        item.roomBooms[0].totalGiftsValue,
                                      ) ??
                                      0;

                                  return min(total, target.toDouble())
                                      .toString();
                                }(),
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  color: ColorManager.green,
                                  fontSize: 15.sp,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                "Lv${state.selectedIndex + 1}",
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  color: ColorManager.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (ConstantsManager.isWakaChatApp &&
                          (item.roomBooms.isNotEmpty))
                        5.hBox,

                      if (state.data?.data != null)
                        Padding(
                          padding: context.paddingSymmetric(horizontal: 20),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: ColorManager.yellow,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ProgressWithImage(
                              progress: (((item.roomBooms.isNotEmpty)
                                      ? double.parse(
                                            state
                                                    .data
                                                    ?.data[state.selectedIndex]
                                                    .roomBooms[0]
                                                    .totalGiftsValue ??
                                                "0",
                                          ) -
                                          double.parse(
                                            state
                                                    .data
                                                    ?.data[state.selectedIndex]
                                                    .minTarget
                                                    .toString() ??
                                                "0",
                                          )
                                      : 0) /
                                  ((item.target) - (item.minTarget)) *
                                  100),
                            ),
                          ),
                        ),

                      8.hBox,

                      if (state.data?.data != null)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Text(
                            StringManager.superBoomHint.tr(),
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              color: ColorManager.white.withOpacity(0.7),
                              fontSize: 11,
                            ),
                          ),
                        ),

                      8.0.hBox,

                      if ((item.rewards.isNotEmpty == true) &&
                          ((item.roomBooms.isEmpty == true) ||
                              (item.roomBooms[0].topContributors.isEmpty ==
                                  true)))
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: ConstantsManager.isWakaChatApp
                                    ? 170.h
                                    : 160.h,
                                width: ScreenUtil().screenWidth * 0.35,
                                child: Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    Positioned(
                                      top: 0,
                                      child: Container(
                                        width: ScreenUtil().screenWidth * 0.35,
                                        height: 160.h,
                                        padding: const EdgeInsets.all(8.0),
                                        decoration: BoxDecoration(
                                          color: ConstantsManager.isWakaChatApp
                                              ? Colors.transparent
                                              : ColorManager.white
                                                  .withOpacity(0.1),
                                          borderRadius:
                                              ConstantsManager.isWakaChatApp
                                                  ? BorderRadius.circular(0)
                                                  : BorderRadius.circular(8),
                                          image: ConstantsManager.isWakaChatApp
                                              ? DecorationImage(
                                                  image: AssetImage(
                                                    AssetsManager
                                                        .bombGiftFrameWaka,
                                                  ),
                                                  fit: BoxFit.fill,
                                                )
                                              : null,
                                        ),
                                        child: Center(
                                          child: _buildGiftWidget(
                                            (state
                                                        .data
                                                        ?.data[
                                                            state.selectedIndex]
                                                        .rewards
                                                        .isNotEmpty ==
                                                    true)
                                                ? state
                                                        .data
                                                        ?.data[
                                                            state.selectedIndex]
                                                        .rewards[0]
                                                        .image
                                                        .split(".")
                                                        .last ??
                                                    ""
                                                : '',
                                            (state
                                                        .data
                                                        ?.data[
                                                            state.selectedIndex]
                                                        .rewards
                                                        .isNotEmpty ==
                                                    true)
                                                ? state
                                                        .data
                                                        ?.data[
                                                            state.selectedIndex]
                                                        .rewards[0]
                                                        .image ??
                                                    ""
                                                : '',
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (ConstantsManager.isWakaChatApp)
                                      Container(
                                        margin: EdgeInsets.symmetric(
                                          horizontal: 5.w,
                                        ),
                                        decoration: BoxDecoration(
                                          image: DecorationImage(
                                            image: AssetImage(
                                              AssetsManager.bombGiftPriceWaka,
                                            ),
                                            fit: BoxFit.fill,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 5.w,
                                            vertical: 3.h,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Image.asset(
                                                AssetsManager.coin,
                                                width: 15.w,
                                                height: 15.h,
                                              ),
                                              Text(
                                                (item.rewards.isNotEmpty ==
                                                        true)
                                                    ? item.rewards[0].price
                                                        .toString()
                                                    : '',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 10.sp,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              8.wBox,
                              Expanded(
                                child: SizedBox(
                                  height: ConstantsManager.isWakaChatApp
                                      ? 170.h
                                      : 160.h,
                                  child: GridView.count(
                                    crossAxisCount: 3,
                                    mainAxisSpacing: 8,
                                    crossAxisSpacing: 8,
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.zero,
                                    children: (state
                                                .data
                                                ?.data[state.selectedIndex]
                                                .rewards
                                                .skip(1)
                                                .map(
                                              (rewardPath) {
                                                return Stack(
                                                  alignment:
                                                      Alignment.bottomCenter,
                                                  children: [
                                                    Container(
                                                      margin: ConstantsManager
                                                              .isWakaChatApp
                                                          ? EdgeInsets.only(
                                                              bottom: 10.h,
                                                            )
                                                          : null,
                                                      padding:
                                                          const EdgeInsets.all(
                                                              4),
                                                      decoration: BoxDecoration(
                                                        color: ConstantsManager
                                                                .isWakaChatApp
                                                            ? Colors.transparent
                                                            : ColorManager.white
                                                                .withOpacity(
                                                                    0.1),
                                                        borderRadius:
                                                            ConstantsManager
                                                                    .isWakaChatApp
                                                                ? BorderRadius
                                                                    .circular(0)
                                                                : BorderRadius
                                                                    .circular(
                                                                        8),
                                                        image: ConstantsManager
                                                                .isWakaChatApp
                                                            ? DecorationImage(
                                                                image:
                                                                    AssetImage(
                                                                  AssetsManager
                                                                      .bombGiftFrameWaka,
                                                                ),
                                                                fit:
                                                                    BoxFit.fill,
                                                              )
                                                            : null,
                                                      ),
                                                      child: Center(
                                                        child: _buildGiftWidget(
                                                          rewardPath.image
                                                              .split(".")
                                                              .last,
                                                          rewardPath.image,
                                                        ),
                                                      ),
                                                    ),
                                                    if (ConstantsManager
                                                        .isWakaChatApp)
                                                      Container(
                                                        decoration:
                                                            BoxDecoration(
                                                          image:
                                                              DecorationImage(
                                                            image: AssetImage(
                                                              AssetsManager
                                                                  .bombGiftPriceWaka,
                                                            ),
                                                            fit: BoxFit.fill,
                                                          ),
                                                        ),
                                                        child: Padding(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                            horizontal: 5.w,
                                                            vertical: 1.h,
                                                          ),
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              Image.asset(
                                                                AssetsManager
                                                                    .coin,
                                                                width: 15.w,
                                                                height: 15.h,
                                                              ),
                                                              Text(
                                                                rewardPath.price
                                                                    .toString(),
                                                                style:
                                                                    TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize:
                                                                      6.sp,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                );
                                              },
                                            ) ??
                                            [])
                                        .toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      if (state.data?.data != null &&
                          (item.roomBooms.isNotEmpty == true) &&
                          (item.roomBooms[0].topContributors.isNotEmpty ==
                              true))
                        Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Container(
                                    color: ColorManager.transparent,
                                    height: 130.h,
                                    child: Stack(
                                      alignment: Alignment.bottomCenter,
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          height: 110.h,
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xff293663),
                                                Color(0xff1a284f),
                                                Color(0xff0b1433),
                                              ],
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                            ),
                                            border: const Border(
                                              top: BorderSide(
                                                  color: ColorManager.white,
                                                  width: 0.3),
                                              left: BorderSide(
                                                  color: ColorManager.white,
                                                  width: 0.3),
                                              right: BorderSide(
                                                  color: ColorManager.white,
                                                  width: 0.3),
                                              bottom: BorderSide
                                                  .none, // No border at the bottom
                                            ),
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(12.5.r),
                                              topRight: Radius.circular(12.5.r),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: -20,
                                          child: Column(
                                            children: [
                                              Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  ImageViewWidget(
                                                    url: (state
                                                                    .data
                                                                    ?.data[state
                                                                        .selectedIndex]
                                                                    .roomBooms[
                                                                        0]
                                                                    .topContributors
                                                                    .length ??
                                                                0) >
                                                            1
                                                        ? state
                                                                .data
                                                                ?.data[state
                                                                    .selectedIndex]
                                                                .roomBooms[0]
                                                                .topContributors[
                                                                    1]
                                                                .img ??
                                                            ""
                                                        : "",
                                                    boxFit: BoxFit.fill,
                                                    width: 70.w,
                                                    height: 70.h,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  Image.asset(
                                                    AssetsManager.topTwoFrame,
                                                    width: 70.w,
                                                    height: 70.h,
                                                  ),
                                                ],
                                              ),
                                              5.hBox,
                                              if ((state
                                                          .data
                                                          ?.data[state
                                                              .selectedIndex]
                                                          .roomBooms[0]
                                                          .topContributors
                                                          .length ??
                                                      0) >
                                                  1)
                                                Row(
                                                  children: [
                                                    Text(
                                                      state
                                                              .data
                                                              ?.data[state
                                                                  .selectedIndex]
                                                              .roomBooms[0]
                                                              .topContributors[
                                                                  1]
                                                              .totalGift ??
                                                          "0",
                                                      style: const TextStyle(
                                                        color: ColorManager
                                                            .agencyYellow,
                                                      ),
                                                    ),
                                                    5.wBox,
                                                    Image.asset(
                                                      AssetsManager.coin,
                                                      width: 20.w,
                                                      height: 20.h,
                                                    )
                                                  ],
                                                ),
                                              if ((state
                                                          .data
                                                          ?.data[state
                                                              .selectedIndex]
                                                          .roomBooms[0]
                                                          .topContributors
                                                          .length ??
                                                      0) >
                                                  1)
                                                SizedBox(
                                                  width: 120.w,
                                                  child: Text(
                                                    item
                                                        .roomBooms[0]
                                                        .topContributors[1]
                                                        .name,
                                                    style: const TextStyle(
                                                      color: ColorManager.white,
                                                    ),
                                                    maxLines: 2,
                                                    textAlign: TextAlign.center,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                10.wBox,
                                Expanded(
                                  child: Container(
                                    color: ColorManager.transparent,
                                    height: 170.h,
                                    child: Stack(
                                      alignment: Alignment.bottomCenter,
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          height: 130.h,
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xff293663),
                                                Color(0xff1a284f),
                                                Color(0xff0b1433),
                                              ],
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                            ),
                                            border: const Border(
                                              top: BorderSide(
                                                  color: ColorManager.white,
                                                  width: 0.3),
                                              left: BorderSide(
                                                  color: ColorManager.white,
                                                  width: 0.3),
                                              right: BorderSide(
                                                  color: ColorManager.white,
                                                  width: 0.3),
                                              bottom: BorderSide
                                                  .none, // No border at the bottom
                                            ),
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(12.5.r),
                                              topRight: Radius.circular(12.5.r),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: -10,
                                          child: Column(
                                            children: [
                                              Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  ImageViewWidget(
                                                    url: item.roomBooms[0]
                                                        .topContributors[0].img,
                                                    boxFit: BoxFit.fill,
                                                    width: 70.w,
                                                    height: 70.h,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  Image.asset(
                                                    AssetsManager.topOneFrame,
                                                    width: 70.w,
                                                    height: 70.h,
                                                  ),
                                                ],
                                              ),
                                              5.hBox,
                                              Row(
                                                children: [
                                                  Text(
                                                    item
                                                        .roomBooms[0]
                                                        .topContributors[0]
                                                        .totalGift,
                                                    style: const TextStyle(
                                                      color: ColorManager
                                                          .agencyYellow,
                                                    ),
                                                  ),
                                                  5.wBox,
                                                  Image.asset(
                                                    AssetsManager.coin,
                                                    width: 20.w,
                                                    height: 20.h,
                                                  )
                                                ],
                                              ),
                                              SizedBox(
                                                width: 120.w,
                                                child: Text(
                                                  state
                                                          .data
                                                          ?.data[state
                                                              .selectedIndex]
                                                          .roomBooms[0]
                                                          .topContributors[0]
                                                          .name ??
                                                      "",
                                                  style: const TextStyle(
                                                    color: ColorManager.white,
                                                  ),
                                                  maxLines: 2,
                                                  textAlign: TextAlign.center,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                10.wBox,
                                Expanded(
                                  child: Container(
                                    color: ColorManager.transparent,
                                    height: 130.h,
                                    child: Stack(
                                      alignment: Alignment.bottomCenter,
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          height: 110.h,
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xff293663),
                                                Color(0xff1a284f),
                                                Color(0xff0b1433),
                                              ],
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                            ),
                                            border: const Border(
                                              top: BorderSide(
                                                  color: ColorManager.white,
                                                  width: 0.3),
                                              left: BorderSide(
                                                  color: ColorManager.white,
                                                  width: 0.3),
                                              right: BorderSide(
                                                  color: ColorManager.white,
                                                  width: 0.3),
                                              bottom: BorderSide.none,
                                            ),
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(12.5.r),
                                              topRight: Radius.circular(12.5.r),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: -20,
                                          child: Column(
                                            children: [
                                              Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  ImageViewWidget(
                                                    url: (state
                                                                    .data
                                                                    ?.data[state
                                                                        .selectedIndex]
                                                                    .roomBooms[
                                                                        0]
                                                                    .topContributors
                                                                    .length ??
                                                                0) >
                                                            2
                                                        ? state
                                                                .data
                                                                ?.data[state
                                                                    .selectedIndex]
                                                                .roomBooms[0]
                                                                .topContributors[
                                                                    2]
                                                                .img ??
                                                            ""
                                                        : "",
                                                    boxFit: BoxFit.fill,
                                                    width: 70.w,
                                                    height: 70.h,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  Image.asset(
                                                    AssetsManager.topThreeFrame,
                                                    width: 70.w,
                                                    height: 70.h,
                                                  ),
                                                ],
                                              ),
                                              5.hBox,
                                              if ((state
                                                          .data
                                                          ?.data[state
                                                              .selectedIndex]
                                                          .roomBooms[0]
                                                          .topContributors
                                                          .length ??
                                                      0) >
                                                  2)
                                                Row(
                                                  children: [
                                                    Text(
                                                      state
                                                              .data
                                                              ?.data[state
                                                                  .selectedIndex]
                                                              .roomBooms[0]
                                                              .topContributors[
                                                                  2]
                                                              .totalGift ??
                                                          "0",
                                                      style: const TextStyle(
                                                        color: ColorManager
                                                            .agencyYellow,
                                                      ),
                                                    ),
                                                    5.wBox,
                                                    Image.asset(
                                                      AssetsManager.coin,
                                                      width: 20.w,
                                                      height: 20.h,
                                                    )
                                                  ],
                                                ),
                                              if ((state
                                                          .data
                                                          ?.data[state
                                                              .selectedIndex]
                                                          .roomBooms[0]
                                                          .topContributors
                                                          .length ??
                                                      0) >
                                                  2)
                                                SizedBox(
                                                  width: 120.w,
                                                  child: Text(
                                                    item
                                                        .roomBooms[0]
                                                        .topContributors[2]
                                                        .name,
                                                    style: const TextStyle(
                                                      color: ColorManager.white,
                                                    ),
                                                    maxLines: 2,
                                                    textAlign: TextAlign.center,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (ConstantsManager.isWakaChatApp)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      AssetsManager.bombFrameWaka,
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 40.h),
                      child: TextWidget(
                        StringManager.superBomb.tr(),
                        style: context.bodyLarge
                            .colorExt(ColorManager.white)
                            .size(15)
                            .bold,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  String getBomImage(String value) {
    // Define the valid breakpoints
    final breakpoints = [0, 20, 40, 60, 80, 95, 100];

    // Try to parse the string to a number
    final numValue = double.tryParse(value) ?? 0;

    // Find the closest breakpoint
    int closest = breakpoints
        .reduce((a, b) => (numValue - a).abs() < (numValue - b).abs() ? a : b);

    // Return the corresponding asset
    switch (closest) {
      case 0:
        return AssetsManager.bom0;
      case 20:
        return AssetsManager.bom20;
      case 40:
        return AssetsManager.bom40;
      case 60:
        return AssetsManager.bom60;
      case 80:
        return AssetsManager.bom80;
      case 95:
        return AssetsManager.bom95;
      case 100:
        return AssetsManager.bom100;
      default:
        return AssetsManager.bom0;
    }
  }
}

class ProgressWithImage extends StatelessWidget {
  final double progress;

  const ProgressWithImage({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      clipBehavior: Clip.none,
      borderRadius: BorderRadius.circular(10),
      child: CustomProgressIndicator(
        progress: (progress.clamp(0, 100)) / 100,
        height: 13,
        backgroundColor: ColorManager.grey.withOpacity(0.3),
        progressColor: ColorManager.yellow,
        indicator: Text(
          "💥",
          style: TextStyle(
            fontSize: 20.sp,
          ),
        ),
      ),
    );
  }
}
