import 'dart:developer';
import 'dart:io';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/core/widgets/md_indicator.dart';
import 'package:general/src/core/widgets/on_multiable_tab.dart';
import 'package:general/src/core/widgets/update_dialog.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/games/games.dart';
import 'package:general/src/features/games/presentation/games/view/widgets/country_widget.dart';
import 'package:general/src/features/home/data/model/my_rooms_model.dart';
import 'package:general/src/features/home/home.dart';
import 'package:general/src/features/home/presentation/home/bloc/fetch_my_room_data_manager/fetch_my_room_data_bloc.dart';
import 'package:general/src/features/home/presentation/home/bloc/fetch_my_room_data_manager/fetch_my_room_data_event.dart';
import 'package:general/src/features/home/presentation/home/bloc/fetch_my_room_data_manager/fetch_my_room_data_state.dart';
import 'package:general/src/features/home/presentation/home/bloc/fetch_top_ranking_manager/fetch_top_ranking_bloc.dart';
import 'package:general/src/features/home/presentation/home/bloc/get_carousel_manager/get_carousel_bloc.dart';
import 'package:general/src/features/home/presentation/home/view/components/countries_dialog.dart';
import 'package:general/src/features/home/presentation/home/view/components/filter_room_page.dart';
import 'package:general/src/features/home/presentation/home/view/components/rank_discover_widget.dart';
import 'package:general/src/features/home/presentation/home/view/widgets/carousel_widget.dart';
import 'package:general/src/features/home/presentation/home/view/widgets/visitors_count.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:zego_express_engine/zego_express_engine.dart';

import 'components/family_cp_card_body.dart';
import 'components/my_room_card.dart';
import 'components/s_r_r_carousel_widget.dart';
import 'components/top_three_room_body.dart';

part 'components/all_view_body.dart';

part 'components/countries_body.dart';

part 'components/discover_view_body.dart';

part 'components/live_view_body.dart';

part 'components/me_view_body.dart';

part 'components/tab_bar_body.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static bool isFirstTime = true;
  static bool isConnectToInternet = true;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final TabController _controller;
  final _bloc = di<HomeBloc>();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    _controller = TabController(
        initialIndex: 1,
        length: ConstantsManager.isShowLive ? 4 : 3,
        vsync: this);
    _controller.addListener(() {
      _bloc.add(ChangeCurrentIndexEvent(currentIndex: _controller.index));
    });

    if (!di<FetchMyRoomDataBloc>().state.requestState.isLoaded) {
      di<FetchMyRoomDataBloc>().add(const FetchMyRoomDataEvent());
    }

    if (!_bloc.state.reqStatePopular.isLoaded) {
      _bloc.add(const FetchPopularRoomsEvent());
    }

    if (!di<DailyPrizesBloc>().state.requestStateGetPrize.isLoaded) {
      di<DailyPrizesBloc>().add(GetDailyPrizesEvent(context: context));
    }

    if (!di<GetCarouselBloc>().state.homeTopState.isLoaded) {
      di<GetCarouselBloc>().add(const GetHomeTopCarouselEvent());
    }
    if (!di<GetCarouselBloc>().state.homeMiddleState.isLoaded) {
      di<GetCarouselBloc>().add(const GetHomeMiddleCarouselEvent());
    }

    if (!di<CountriesBloc>().state.requestState.isLoaded) {
      di<CountriesBloc>().add(const FetchCountriesEvent());
    }

    if (!di<FetchTopUserImageBloc>().state.requestState.isLoaded) {
      di<FetchTopUserImageBloc>().add(const FetchTopUserImageEvent());
    }
    _bloc.add(const PopularAddListenerEvent());

    super.initState();
  }

  @override
  void dispose() {
    _bloc.add(const PopularRemoveListenerEvent());
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      floatingActionButton: ConstantsManager.isReelsVisible
          ? BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
              bloc: di<FetchUserDataBloc>(),
              builder: (context, state) {
                if (state.userEntity?.gameAvailable != null &&
                    state.userEntity?.gameAvailable == true) {
                  return GestureDetector(
                    onTap: () => context.pushNamedRoute(Routes.gamesPage),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ColorManager.primary,
                      ),
                      child: CircleAvatar(
                        backgroundColor: ColorManager.transparent,
                        radius: 30.r,
                        child: Image.asset(
                          AssetsManager.gameIconHome,
                          height: 38,
                          width: 38,
                          fit: BoxFit.fill,
                          color: ColorManager.white,
                        ),
                      ),
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            )
          : null,
      body: BackgroundImgWidget(
        child: BlocBuilder<HomeBloc, HomeState>(
          bloc: di<HomeBloc>(),
          builder: (context, state) {
            return DefaultTabController(
              length: ConstantsManager.isShowLive ? 4 : 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstantsManager.isTempoApp ? 0.hBox : 28.0.hBox,
                  _TabBarBody(controller: _controller),
                  Expanded(
                    child: TabBarView(
                      controller: _controller,
                      children: [
                        _MeViewBody(
                          bloc: _bloc,
                          controller: _controller,
                        ),
                        _AllViewBody(bloc: _bloc),
                        if (ConstantsManager.isShowLive)
                          _LiveViewBody(bloc: _bloc),
                        _DiscoverViewBody(bloc: _bloc),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
