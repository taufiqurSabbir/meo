import 'package:general/src/core/widgets/level_container.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/core/widgets/vip_container.dart';
import 'package:general/src/features/family/domain/entities/family_rank_entity.dart';
import 'package:general/src/features/games/games.dart';

// import 'package:general/src/features/games/presentation/ranking/components/agency_rank/rank_agency_body.dart';
import 'package:general/src/features/games/presentation/ranking/components/agency_rank/rank_Agency_body.dart';

import 'widgets/rank_tab_bar.dart';

part 'components/center_shadow_body.dart';

part 'components/inner_tab_bar.dart';

part 'components/rank_body.dart';

part 'components/rank_container_widget.dart';

part 'widgets/item_rank_top_three.dart';

part 'widgets/top_three_widget.dart';

part 'widgets/user_info_rank_widget.dart';

class RankScreen extends StatefulWidget {
  final int? initialIndex;

  const RankScreen({this.initialIndex, super.key});

  @override
  State<RankScreen> createState() => RankScreenState();
}

class RankScreenState extends State<RankScreen> with TickerProviderStateMixin {
  late final TabController _rankController;
  late final TabController _charmController;
  late final TabController _roomController;
  late final TabController _wealthController;
  late final TabController _gameController;
  late final TabController _agencyController;
  static late ValueNotifier<int> innerTabNotifier;

  // Debounce for tab changes
  int? _lastTabIndex;
  DateTime? _lastTabChange;
  static const Duration _tabDebounceDuration = Duration(milliseconds: 350);
  final List<VoidCallback> _controllerListeners = [];

  @override
  void initState() {
    super.initState();
    innerTabNotifier = ValueNotifier<int>(0);
    _rankController = TabController(
      length: 5,
      vsync: this,
      initialIndex: widget.initialIndex ?? 0,
    );
    _wealthController = TabController(length: 3, vsync: this);
    _charmController = TabController(length: 3, vsync: this);
    _roomController = TabController(length: 3, vsync: this);
    _gameController = TabController(length: 3, vsync: this);
    _agencyController = TabController(length: 3, vsync: this);

    // First time: update images and fetch data for initialIndex
    _handleImagesSelection();
    _fetchIfNeeded(widget.initialIndex ?? 0);

    // Debounced tab change listener
    _rankController.addListener(() {
      if (!_rankController.indexIsChanging) {
        final now = DateTime.now();
        if (_lastTabIndex == _rankController.index &&
            _lastTabChange != null &&
            now.difference(_lastTabChange!) < _tabDebounceDuration) {
          return;
        }
        _lastTabIndex = _rankController.index;
        _lastTabChange = now;
        _handleImagesSelection();
        _fetchIfNeeded(_rankController.index);
        switch (_rankController.index) {
          case 0:
            innerTabNotifier.value = _roomController.index;
            break;
          case 1:
            innerTabNotifier.value = _wealthController.index;
            break;
          case 2:
            innerTabNotifier.value = _charmController.index;
            break;
          case 3:
            innerTabNotifier.value = _gameController.index;
            break;
          case 4:
            innerTabNotifier.value = _agencyController.index;
            break;
        }
      }
    });

    attach(_wealthController);
    attach(_charmController);
    attach(_roomController);
    attach(_gameController);
    attach(_agencyController);
  }

  void attach(TabController controller) {
    final listener = () {
      if (!controller.indexIsChanging) {
        innerTabNotifier.value = controller.index;
      }
    };
    controller.addListener(listener);
    _controllerListeners.add(listener);
  }

  @override
  void dispose() {
    // 🧹 remove listeners before disposing controllers
    final controllers = [
      _rankController,
      _wealthController,
      _charmController,
      _roomController,
      _gameController,
      _agencyController,
    ];

    for (int i = 0; i < controllers.length; i++) {
      controllers[i].removeListener(_controllerListeners[i]);
    }

    for (final c in controllers) {
      c.dispose();
    }

    innerTabNotifier.dispose();
    super.dispose();
  }

  void _handleImagesSelection() {
    di<RankingBloc>()
        .add(HandleInfoCurrentRankEvent(currentIndex: _rankController.index));
  }

  void _fetchIfNeeded(int index) {
    final bloc = di<RankingBloc>();
    // Only fetch if not already loading or loaded recently (simple cache)
    switch (index) {
      case 0: // Rooms
        if (bloc.state.rDState != RequestState.loaded &&
            bloc.state.rDState != RequestState.loading) {
          bloc.add(const FetchRoomsDayEvent());
        }
        if (bloc.state.rWState != RequestState.loaded &&
            bloc.state.rWState != RequestState.loading) {
          bloc.add(const FetchRoomWeeklyEvent());
        }
        if (bloc.state.rMState != RequestState.loaded &&
            bloc.state.rMState != RequestState.loading) {
          bloc.add(const FetchRoomMonthlyEvent());
        }
        break;
      case 1: // Coins (Wealth)
        if (bloc.state.cDState != RequestState.loaded &&
            bloc.state.cDState != RequestState.loading) {
          bloc.add(const FetchCoinsDayEvent());
        }
        if (bloc.state.cWState != RequestState.loaded &&
            bloc.state.cWState != RequestState.loading) {
          bloc.add(const FetchCoinsWeeklyEvent());
        }
        if (bloc.state.cMState != RequestState.loaded &&
            bloc.state.cMState != RequestState.loading) {
          bloc.add(const FetchCoinsMonthlyEvent());
        }
        break;
      case 2: // Diamonds (Charm)
        if (bloc.state.dDState != RequestState.loaded &&
            bloc.state.dDState != RequestState.loading) {
          bloc.add(const FetchDiamondsDayEvent());
        }
        if (bloc.state.dWState != RequestState.loaded &&
            bloc.state.dWState != RequestState.loading) {
          bloc.add(const FetchDiamondsWeeklyEvent());
        }
        if (bloc.state.dMState != RequestState.loaded &&
            bloc.state.dMState != RequestState.loading) {
          bloc.add(const FetchDiamondsMonthlyEvent());
        }
        break;
      case 3: // Gamers
        if (bloc.state.gDState != RequestState.loaded &&
            bloc.state.gDState != RequestState.loading) {
          bloc.add(const FetchGamersDayEvent());
        }
        if (bloc.state.gWState != RequestState.loaded &&
            bloc.state.gWState != RequestState.loading) {
          bloc.add(const FetchGamersWeeklyEvent());
        }
        if (bloc.state.gMState != RequestState.loaded &&
            bloc.state.gMState != RequestState.loading) {
          bloc.add(const FetchGamersMonthlyEvent());
        }
        break;
      case 4: // Agency
        if (bloc.state.agencyDState != RequestState.loaded &&
            bloc.state.agencyDState != RequestState.loading) {
          bloc.add(const FetchAgencyDayEvent());
        }
        if (bloc.state.agencyWState != RequestState.loaded &&
            bloc.state.agencyWState != RequestState.loading) {
          bloc.add(const FetchAgencyWeeklyEvent());
        }
        if (bloc.state.agencyMState != RequestState.loaded &&
            bloc.state.agencyMState != RequestState.loading) {
          bloc.add(const FetchAgencyMonthlyEvent());
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RankingBloc, RankingStates>(
      bloc: di<RankingBloc>(),
      builder: (context, state) {
        final overlayColor = state.index == 0
            ? const Color(0xffFFC73A).withValues(alpha: 0.4)
            : state.index == 1
                ? const Color(0xffFFE83A).withValues(alpha: 0.4)
                : state.index == 2
                    ? const Color(0xffFDA057).withValues(alpha: 0.4)
                    : const Color(0xff7468FB).withValues(alpha: 0.1);

        final centerShadowColor = state.index == 0
            ? const Color(0xffFFC73A)
            : state.index == 1
                ? const Color(0xffFEE93A)
                : state.index == 2
                    ? const Color(0xffFDA057)
                    : const Color(0xff7468FB);

        return Scaffold(
          backgroundColor: ColorManager.transparent,
          body: Container(
            height: ScreenUtil().screenHeight,
            width: ScreenUtil().screenWidth,
            decoration: BoxDecoration(color: state.backgroundColor),
            child: Stack(
              children: [
                Image.asset(
                  AssetsManager.rankBackground,
                  fit: BoxFit.fill,
                  height: ScreenUtil().screenHeight,
                  width: ScreenUtil().screenWidth,
                  filterQuality: FilterQuality.low,
                ),
                Container(
                  height: ScreenUtil().screenHeight,
                  width: ScreenUtil().screenWidth,
                  color: overlayColor,
                ),
                Positioned(
                  bottom: 320.h,
                  left: 70.h,
                  right: 70.h,
                  child: CenterShadowBody(
                    color: centerShadowColor,
                  ),
                ),
                Column(
                  children: [
                    AppBarWidget(
                      title: StringManager.ranking.tr(),
                      backgroundColor: ColorManager.transparent,
                      titleStyle: context.titleLarge.bold
                          .colorExt(ColorManager.whiteColor),
                      iconColor: ColorManager.white,
                    ),
                    TopTabBar(controller: _rankController, fromRoom: false),
                    Expanded(
                      child: TabBarView(
                        controller: _rankController,
                        children: [
                          // 0) ROOMS
                          RankBody(
                            rankController: _rankController,
                            controller: _roomController,
                            reqStateDay: state.rDState,
                            reqStateWeak: state.rWState,
                            reqStateMonth: state.rMState,
                            usersRankDay: state.usersRankRD,
                            usersRankWeak: state.usersRankRW,
                            usersRankMonth: state.usersRankRM,
                            index: 0,
                            imageRank: state.imageRank,
                            color: state.backgroundColor,
                            onTapDay: () => di<RankingBloc>()
                                .add(const FetchRoomsDayEvent()),
                            onTapWeek: () => di<RankingBloc>()
                                .add(const FetchRoomWeeklyEvent()),
                            onTapMonthly: () => di<RankingBloc>()
                                .add(const FetchRoomMonthlyEvent()),
                            isPhoto: _rankController.index != 0,
                          ),

                          // 1) COINS (Wealth)
                          RankBody(
                            rankController: _rankController,
                            controller: _wealthController,
                            reqStateDay: state.cDState,
                            reqStateWeak: state.cWState,
                            reqStateMonth: state.cMState,
                            usersRankDay: state.usersRankCD,
                            usersRankWeak: state.usersRankCW,
                            usersRankMonth: state.usersRankCM,
                            index: 1,
                            imageRank: state.imageRank,
                            color: state.backgroundColor,
                            onTapDay: () => di<RankingBloc>()
                                .add(const FetchCoinsDayEvent()),
                            onTapWeek: () => di<RankingBloc>()
                                .add(const FetchCoinsWeeklyEvent()),
                            onTapMonthly: () => di<RankingBloc>()
                                .add(const FetchCoinsMonthlyEvent()),
                            isPhoto: _rankController.index != 1,
                          ),

                          // 2) DIAMONDS (Charm)
                          RankBody(
                            rankController: _rankController,
                            controller: _charmController,
                            reqStateDay: state.dDState,
                            reqStateWeak: state.dWState,
                            reqStateMonth: state.dMState,
                            usersRankDay: state.usersRankDD,
                            usersRankWeak: state.usersRankDW,
                            usersRankMonth: state.usersRankDM,
                            index: 2,
                            imageRank: state.imageRank,
                            color: state.backgroundColor,
                            onTapDay: () => di<RankingBloc>()
                                .add(const FetchDiamondsDayEvent()),
                            onTapWeek: () => di<RankingBloc>()
                                .add(const FetchDiamondsWeeklyEvent()),
                            onTapMonthly: () => di<RankingBloc>()
                                .add(const FetchDiamondsMonthlyEvent()),
                            isPhoto: _rankController.index != 2,
                          ),

                          // 3) GAMERS
                          RankBody(
                            rankController: _rankController,
                            controller: _gameController,
                            reqStateDay: state.gDState,
                            reqStateWeak: state.gWState,
                            reqStateMonth: state.gMState,
                            usersRankDay: state.usersRankGD,
                            usersRankWeak: state.usersRankGW,
                            usersRankMonth: state.usersRankGM,
                            index: 3,
                            imageRank: state.imageRank,
                            color: state.backgroundColor,
                            onTapDay: () => di<RankingBloc>()
                                .add(const FetchGamersDayEvent()),
                            onTapWeek: () => di<RankingBloc>()
                                .add(const FetchGamersWeeklyEvent()),
                            onTapMonthly: () => di<RankingBloc>()
                                .add(const FetchGamersMonthlyEvent()),
                            isPhoto: _rankController.index != 3,
                          ),

                          // 4) AGENCY
                          RankAgencyBody(
                            controller: _agencyController,
                            rankController: _rankController,
                            reqStateDay: state.agencyDState,
                            reqStateWeak: state.agencyWState,
                            reqStateMonth: state.agencyMState,
                            usersAgencyRankDay: state.usersRankAgencyD,
                            usersAgencyRankWeek: state.usersRankAgencyW,
                            usersAgencyRankMonth: state.usersRankAgencyM,
                            index: 4,
                            imageRank: state.imageRank,
                            color: state.backgroundColor,
                            onTapDay: () => di<RankingBloc>()
                                .add(const FetchAgencyDayEvent()),
                            onTapWeek: () => di<RankingBloc>()
                                .add(const FetchAgencyWeeklyEvent()),
                            onTapMonthly: () => di<RankingBloc>()
                                .add(const FetchAgencyMonthlyEvent()),
                            isPhoto: _rankController.index != 4,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
