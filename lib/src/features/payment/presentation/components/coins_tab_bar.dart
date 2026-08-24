import 'package:general/src/features/auth/domain/entities/my_store_entity.dart';
import 'package:general/src/features/payment/presentation/bloc/buy_coins_bloc/buy_coins_bloc.dart';
import 'package:general/src/features/payment/presentation/bloc/buy_coins_bloc/buy_coins_event.dart';
import 'package:general/src/features/payment/presentation/bloc/buy_coins_bloc/buy_coins_state.dart';
import 'package:general/src/features/profile/presentation/coins/bloc/my_store_bloc/my_store_bloc.dart';

import '../../../../../reels_viewer/reels_viewer.dart';

class CoinsTabBar extends StatefulWidget {
  final TabController controller;
  final TabController dollarsController;
  final String txt;
  final Color? color;

  const CoinsTabBar(
      {required this.controller,
      super.key,
      required this.txt,
      required this.dollarsController,
      required this.color});

  @override
  State<CoinsTabBar> createState() => _CoinsTabBarState();
}

class _CoinsTabBarState extends State<CoinsTabBar> {
  final ValueNotifier<int> selectedTabNotifier = ValueNotifier<int>(0);

  void _onTap(int index) {
    if (index != 0) {
    } else {
      widget.dollarsController.index = index;
    }
  }

  @override
  void initState() {
    super.initState();
    widget.dollarsController.addListener(() {
      selectedTabNotifier.value = widget.dollarsController.index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabIndex = widget.controller.index;
    final isDiamondEnabled = widget.txt == StringManager.diamond.tr();
    final String currentTabLabel;
    if (tabIndex == 0) {
      currentTabLabel = StringManager.coins.tr();
    } else if (tabIndex == 1 && isDiamondEnabled) {
      currentTabLabel = StringManager.diamond.tr();
    } else {
      currentTabLabel = StringManager.profits.tr();
    }

    return BlocBuilder<BuyCoinsBloc, BuyCoinsState>(
      bloc: di<BuyCoinsBloc>(),
      builder: (context, state) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            _buildBackgroundIcon(state),
            _buildTabBar(context, state),

            // Conditional tab content
            if (currentTabLabel == StringManager.coins.tr())
              _buildCoinsUI(state)
            else if (currentTabLabel == StringManager.diamond.tr())
              _buildDiamondsUI(state)
            else if (currentTabLabel == StringManager.profits.tr())
              _buildDollarsUI(state),
          ],
        );
      },
    );
  }

  Widget _buildBackgroundIcon(BuyCoinsState state) {
    return Positioned(
      top: -4,
      right: 120,
      child: Image.asset(
        state.controllerIndex == 0
            ? AssetsManager.coinsVip
            : widget.txt == StringManager.diamond.tr()
                ? AssetsManager.diamondsIcon
                : AssetsManager.dollar1,
        width: 130.w,
        fit: BoxFit.fill,
        opacity: const AlwaysStoppedAnimation(0.1),
      ),
    );
  }

  Widget _buildTabBar(BuildContext context, BuyCoinsState state) {
    return Container(
      padding: context.paddingOnly(bottom: 50),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(20.r),
          bottomLeft: Radius.circular(20.r),
        ),
      ),
      child: Container(
        padding: context.paddingSymmetric(horizontal: 10, vertical: 5),
        margin: context.paddingAll(15),
        decoration: BoxDecoration(
          color: ColorManager.white.withValues(alpha: (0.2)),
          borderRadius: 30.radius,
        ),
        child: TabBar(
          controller: widget.controller,
          isScrollable: false,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerHeight: 0,
          indicator: BoxDecoration(
            color: ColorManager.white,
            borderRadius: 25.radius,
          ),
          onTap: (value) =>
              di<BuyCoinsBloc>().add(ChangeValueEvent(controllerIndex: value)),
          labelColor: ColorManager.walletCard,
          indicatorColor: ColorManager.transparent,
          labelPadding: context.paddingSymmetric(horizontal: 10, vertical: 5),
          unselectedLabelStyle: context.bodyMedium
              .colorExt(ColorManager.whiteColor.withValues(alpha: (0.8)))
              .size(16),
          labelStyle: context.bodyMedium.w600.colorExt(widget.color!),
          tabs: [
            TextWidget(StringManager.coins.tr()),
            if ((!(StringManager.userType[1]! || StringManager.userType[2]!)))
              TextWidget(StringManager.diamond.tr()),
            TextWidget(StringManager.profits.tr()),
          ],
        ),
      ),
    );
  }

  Widget _buildCoinsUI(BuyCoinsState state) {
    return _buildCommonBottomSheet(
      iconPath: AssetsManager.coinsVip,
      valueBuilder: (myStore) => myStore?.coins.toString() ?? '0',
      onTapRoute: Routes.billPage,
    );
  }

  Widget _buildDiamondsUI(BuyCoinsState state) {
    return _buildCommonBottomSheet(
      iconPath: AssetsManager.diamondsIcon,
      valueBuilder: (myStore) => myStore?.diamonds.toString() ?? '0',
      onTapRoute: Routes.diamondRecord,
    );
  }

  Widget _buildDollarsUI(BuyCoinsState state) {
    return _buildCommonBottomSheet(
      iconPath: AssetsManager.dollar1,
      valueBuilder: (myStore) => Methods()
          .convertToAbbreviatedString(myStore?.userUsd ?? 0)
          .toString(),
      onTapRoute: Routes.agencyMemberChargesHistoryScreen,
      includeProfitTabs: true,
    );
  }

  Widget _buildCommonBottomSheet({
    required String iconPath,
    required String Function(MyStoreEntity? myStore) valueBuilder,
    required String onTapRoute,
    bool includeProfitTabs = false,
  }) {
    return Positioned(
      bottom: includeProfitTabs ? -155.h : -90.h,
      child: Container(
        width: 360.w,
        height: includeProfitTabs
            ? (HiveManager().getData(
                        KeysManager.USER_BOX, KeysManager.LANG_CODE_KEY) ==
                    'ar'
                ? 184.h
                : 195.h)
            : 125.h,
        margin: context.paddingSymmetric(horizontal: 15),
        padding: context.paddingAll(10),
        decoration: BoxDecoration(
          color: ColorManager.white,
          borderRadius: 10.radius,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextWidget(widget.txt,
                    style: context.bodyMedium
                        .size(16)
                        .w600
                        .colorExt(ColorManager.blackColor)),
                InkWell(
                  onTap: () => Navigator.pushNamed(context, onTapRoute),
                  child: Container(
                    padding:
                        context.paddingSymmetric(horizontal: 15, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: 20.radius,
                      color: ColorManager.grey2.withValues(alpha: (0.1)),
                    ),
                    child: TextWidget(
                      "${StringManager.record.tr()}>",
                      style: context.bodyMedium.size(14).w600.colorExt(
                          ColorManager.blackColor.withValues(alpha: (0.4))),
                    ),
                  ),
                ),
              ],
            ),
            8.hBox,
            Row(
              children: [
                Image.asset(iconPath, height: 30),
                5.wBox,
                BlocBuilder<MyStoreBloc, MyStoreState>(
                  bloc: di<MyStoreBloc>(),
                  builder: (context, myStoreState) {
                    return TextWidget(
                      valueBuilder(myStoreState.myStore),
                      style: context.bodyMedium
                          .size(30)
                          .w700
                          .colorExt(ColorManager.blackColor),
                    );
                  },
                ),
              ],
            ),
            8.hBox,
            if (includeProfitTabs) _buildProfitTabs(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfitTabs() {
    final labels = [
      StringManager.directTransfer.tr(),
      StringManager.selfWithdrawal.tr(),
      StringManager.agentWithdrawal.tr(),
      StringManager.internalSale.tr(),
    ];

    return ValueListenableBuilder<int>(
      valueListenable: selectedTabNotifier,
      builder: (context, selectedIndex, _) {
        return Column(
          children: [
            Row(
              children: List.generate(4, (index) {
                final iconPath = 'assets/icons/icon_${index + 1}.png';
                final isComingSoon = index != 0;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => _onTap(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Stack(
                        alignment: Alignment.topRight,
                        children: [
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              child:
                                  Image.asset(iconPath, width: 24, height: 24),
                            ),
                          ),
                          if (isComingSoon)
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  StringManager.comingSoon.tr(),
                                  style: context.bodySmall
                                      .colorExt(ColorManager.white)
                                      .copyWith(fontSize: 10),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
            Row(
              children: List.generate(4, (index) {
                return Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: selectedIndex == index
                        ? SizedBox(
                            width: ScreenUtil().screenWidth * 0.3,
                            child: Text(
                              labels[index],
                              key: ValueKey(index),
                              style: context.bodySmall
                                  .colorExt(ColorManager.black)
                                  .size(12),
                            ),
                          )
                        : const SizedBox(height: 18),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}
