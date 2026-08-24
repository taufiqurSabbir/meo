import 'package:general/src/core/index.dart';
import 'package:general/src/features/profile/presentation/coins/bloc/my_store_bloc/my_store_bloc.dart';
import 'package:general/src/features/profile/profile.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

part 'widgets/coins_to_dollars_item.dart';
part 'components/tab_bar_wallet.dart';
part 'components/tab_bar_view_coins_body.dart';
part 'components/tab_bar_view_diamond.dart';
part 'widgets/golden_diamond_card.dart';

class CoinsPage extends StatefulWidget {
  const CoinsPage({super.key});

  @override
  State<CoinsPage> createState() => _CoinsPageState();
}

class _CoinsPageState extends State<CoinsPage> with TickerProviderStateMixin {
  final GoldCoinBloc _goldCoinBloc = di<GoldCoinBloc>();

  int? selectedCardIndex;
  @override
  void initState() {
    if (!_goldCoinBloc.state.reqState.isLoaded) {
      _goldCoinBloc.add(const GetGoldCoinDataEvent());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldCoinBloc, GoldCoinState>(
      bloc: _goldCoinBloc,
      builder: (context, state) {
        return Scaffold(
          appBar: AppBarWidget(
            title: StringManager.rechargeCoins.tr(),
            titleStyle: context.bodyMedium
                .size(13)
                .w500
                .colorExt(ColorManager.appBarTitlegrey),
            actions: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                child: InkWell(
                  onTap: () {
                    Navigator.pushNamed(context, Routes.billPage);
                  },
                  child: Image.asset(
                    AssetsManager.billIcon,
                    color: ColorManager.black,
                    scale: 3,
                  ),
                ),
              ),
            ],
          ),
          body: RefreshIndicatorWidget(
            onRefresh: () async {
              _goldCoinBloc.add(const GetGoldCoinDataEvent());
              di<MyStoreBloc>().add(const GetMyStoreEvent(isLoading: false));
            },
            child: HandlingDataWidget(
              reqState: state.reqState,
              title: StringManager.noDataYet.tr(),
              subTitle: StringManager.pleaseTryAgine.tr(),
              onTap: () {
                _goldCoinBloc.add(const GetGoldCoinDataEvent());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: context.paddingSymmetric(horizontal: 15),
                  child: Column(
                    children: [
                      15.hBox,
                      Container(
                        width: ScreenUtil().screenWidth,
                        height: 150.h,
                        decoration: BoxDecoration(
                          color: ColorManager.textTabBar,
                          borderRadius: 10.radius,
                          image: DecorationImage(
                            alignment: Alignment.bottomLeft,
                            image: AssetImage(AssetsManager.rechargeCoinsIcon),
                            scale: 3,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextWidget(
                              StringManager.coins.tr(),
                              style: context.bodySmall
                                  .size(12)
                                  .w500
                                  .colorExt(ColorManager.lightGray2),
                            ),
                            10.hBox,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  AssetsManager.starCoinsIcon,
                                  scale: 3,
                                ),
                                BlocBuilder<MyStoreBloc, MyStoreState>(
                                  bloc: di<MyStoreBloc>(),
                                  builder: (context, state) {
                                    return TextWidget(
                                      '${state.myStore?.coins ?? 0}',
                                      style: context.bodyMedium.w700
                                          .colorExt(ColorManager.whiteColor)
                                          .size(30),
                                    );
                                  },
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                      20.hBox,
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemBuilder: (context, index) => state.data.isNotEmpty
                            ? GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AnimatedDialog(
                                      title: StringManager.confirmation.tr(),
                                      description:
                                          StringManager.youWillRecharge(
                                        coin: state.data[index].coin.toString(),
                                        price: state.data[index].usd.toString(),
                                      ),
                                      conText: StringManager.confirm.tr(),
                                      onTap: () {
                                        Navigator.pop(context);
                                      },
                                    ),
                                  );
                                },
                                child: CoinsToDollarsItem(
                                  goldCoinsEntity: state.data[index],
                                ),
                              )
                            : const SizedBox.shrink(),
                        itemCount:
                            state.data.isNotEmpty ? state.data.length : 0,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/*

 Scaffold(
          appBar: AppBarWidget(
            title: StringManager.wallet.tr(),
            titleStyle: context.bodyMedium
                .size(13)
                .w500
                .colorExt(ColorManager.appBarTitlegrey),
            actions: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.0.w),
                child: InkWell(
                  onTap: () {
                    Navigator.pushNamed(context, Routes.billPage);
                  },
                  child: Image.asset(
                    AssetsManager.billIcon,
                    color: ColorManager.black,
                    scale: 2,
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            ColorManager.primary.withOpacity(0.15),
                        radius: 22.r,
                        child: ImageWidget(
                          height: 20.h,
                          width: 20.w,
                          image: AssetsManager.contactIcon,
                          boxFit: BoxFit.cover,
                        ),
                      ),
                      10.wBox,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextWidget(
                            StringManager.contactSeller.tr(),
                            style: context.bodyMedium.bold.copyWith(
                                fontSize: 13.sp, color: ColorManager.white),
                          ),
                          TextWidget(
                            MyDataModel.getInstance().companyNumber ??
                                '', // "+1 (202) 773-7827",
                            style: context.bodyMedium.w400.copyWith(
                                fontSize: 12.sp, color: ColorManager.white),
                          )
                        ],
                      ),
                      const Spacer(),
                      InkWell(
                        borderRadius: BorderRadius.circular(30.r),
                        onTap: () {
                          if (MyDataModel.getInstance().companyNumber != null) {
                            launchUrl(
                              Uri.parse(
                                  'https://wa.me/${MyDataModel.getInstance().companyNumber}'),
                            );
                          }
                        },
                        child: Container(
                          height: 30.h,
                          width: 100.w,
                          decoration: BoxDecoration(
                            color: ColorManager.greenWhatsApp,
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Image.asset(
                                AssetsManager.whatsApp,
                                color: ColorManager.white,
                                scale: 4,
                              ),
                              3.wBox,
                              TextWidget(
                                StringManager.message.tr(),
                                style: context.bodyMedium.bold.copyWith(
                                    fontSize: 12.sp, color: ColorManager.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  20.hBox,
                  CoinsCardBuilder(
                    colors: [
                      ColorManager.profileCardColor.withOpacity(0.5),
                      ColorManager.profileCardColor,
                      ColorManager.profileCardColor,
                    ],
                    title: StringManager.avaiableCoins.tr(),
                    trailing: Row(
                      children: [
                        Image.asset(
                          AssetsManager.availableCoin,
                          fit: BoxFit.cover,
                          height: 16.h,
                          width: 16.w,
                        ),
                        10.wBox,
                        BlocBuilder<MyStoreBloc, MyStoreState>(
                          bloc: di<MyStoreBloc>(),
                          builder: (context, state) {
                            return TextWidget(
                              "${state.myStore?.coins}",
                              overflow: TextOverflow.clip,
                              style: context.bodyMedium.bold
                                  .size(15)
                                  .colorExt(
                                    ColorManager.white,
                                  )
                                  .copyWith(
                                      fontFamily: StringManager.fontFamily),
                            );
                          },
                        ),
                      ],
                    ),
                    onTap: () {},
                  ),
                  10.hBox,
                  CoinsCardBuilder(
                    colors: ColorManager.familyColors,
                    title: StringManager.myIncome2,
                    trailing: BlocBuilder<MyStoreBloc, MyStoreState>(
                      bloc: di<MyStoreBloc>(),
                      builder: (context, state) {
                        return TextWidget(
                          "\$${state.myStore?.userUsd}",
                          overflow: TextOverflow.clip,
                          style: context.bodyMedium.bold
                              .size(15)
                              .colorExt(
                                ColorManager.white,
                              )
                              .copyWith(fontFamily: StringManager.fontFamily),
                        );
                      },
                    ),
                    onTap: () {},
                  ),
                  10.hBox,
                  CoinsCardBuilder(
                    colors: ColorManager.hostColors,
                    title: StringManager.exchangeDiamond,
                    onTap: () {
                      Navigator.pushNamed(context, Routes.rechargeDiamondPage);
                    },
                  ),
                  10.hBox,
                  CoinsCardBuilder(
                    colors: ColorManager.agencyColors,
                    title: StringManager.withdrawal,
                    onTap: () {
                      Navigator.pushNamed(context, Routes.hostWithdrawel);
                    },
                  ),
                  20.hBox,
                  TextWidget(
                    StringManager.rechargeOptions.tr(),
                    style: context.bodyMedium.w500
                        .copyWith(fontSize: 16.sp, color: ColorManager.white),
                  ),
                  10.hBox,
                  HandlingDataWidget(
                    title: StringManager.noDataYet.tr(),
                    subTitle: StringManager.pleaseTryAgine.tr(),
                    reqState: state.reqState,
                    child: GridView.builder(
                      shrinkWrap: true,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        // mainAxisSpacing: 2,
                        childAspectRatio: 110 / 129,
                      ),
                      itemCount: state.data.length,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        return RechargeCoinsDiamondItem(
                          isCoins: true,
                          isSelected: selectedCardIndex == index,
                          coins: "\$ ${state.data[index].usd}",
                          diamonds: state.data[index].coin.toString(),
                          onTap: () {
                            setState(() {
                              if (selectedCardIndex == index) {
                                selectedCardIndex = null;
                              } else {
                                selectedCardIndex = index;
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: context.paddingSymmetric(vertical: 10, horizontal: 15),
            child: ButtonWidget(
              onPressed: () {
                if (selectedCardIndex != null) {
                  showDialog(
                    context: context,
                    builder: (context) => AnimatedDialog(
                      title: StringManager.confirmation,
                      description: StringManager.youWillRecharge(
                        coin: state.data[selectedCardIndex!].coin.toString(),
                        price: state.data[selectedCardIndex!].usd.toString(),
                      ),
                      conText: StringManager.confirm,
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                  );
                }
              },
              title: StringManager.rechargeNow.tr(),
              backgroundColors: ColorManager.saveButtonColors,
              radius: 5.r,
              width: 350,
              height: 60,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        )
*/

class CoinsCardBuilder extends StatelessWidget {
  const CoinsCardBuilder({
    super.key,
    required this.title,
    required this.onTap,
    this.trailing,
    required this.colors,
  });
  final String title;
  final Widget? trailing;
  final void Function()? onTap;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 60.h,
        padding: context.paddingSymmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: colors),
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextWidget(
              title,
              overflow: TextOverflow.clip,
              style: context.bodyMedium.bold
                  .size(15)
                  .colorExt(
                    ColorManager.whiteColor,
                  )
                  .copyWith(fontFamily: StringManager.fontFamily),
            ),
            // trailing ??
            // ImageWidget(
            //   image: AssetsManager.arrowForwardIcon,
            //   height: 10.h,
            //   width: 10.w,
            // ),
          ],
        ),
      ),
    );
  }
}

/*

Scaffold(
        body: Padding(
          padding: context.paddingSymmetric(horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppBarWidget(
                title: StringManager.wallet.tr(),
                titleStyle: context.titleLarge.w700,
                actions: [
                  InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, Routes.billPage);
                    },
                    child: Image.asset(
                      AssetsManager.pilling,
                      scale: 2,
                    ),
                  ),
                ],
              ),
              5.hBox,
              TabBarRechargeWidget(
                controller: controller,
              ),
              Expanded(
                child: TabBarView(
                    controller: controller,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      TabBarViewCoinsBody(),
                      const TabBarViewDiamond(),
                    ]),
              ),
            ],
          ),
        ),
      )

      */
