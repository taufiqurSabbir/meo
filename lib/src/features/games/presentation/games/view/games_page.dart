import 'dart:async';
import 'dart:math';
import 'package:general/src/features/games/domain/entities/game_entity.dart';
import 'package:general/src/features/games/games.dart';
import 'package:general/src/features/profile/presentation/coins/bloc/my_store_bloc/my_store_bloc.dart';
import 'package:general/src/features/room/presentation/component/games/baishun_game_web_view.dart';
import 'package:general/src/features/room/presentation/component/games/leader_cc_game_web_view_screen.dart';
// import 'package:general/src/features/room/presentation/component/games/old_games_web_view.dart';
import 'package:general/src/features/room/presentation/manager/open_game_manager/open_game_bloc.dart';
import 'package:general/src/features/room/presentation/manager/open_game_manager/open_game_event.dart';
import 'package:general/src/features/room/room.dart';
import 'widgets/game_room_card_item.dart';

part 'components/games_tab_view_body.dart';
part 'components/tab_bar_body.dart';

class GamesPage extends StatefulWidget {
  const GamesPage({super.key});

  @override
  State<GamesPage> createState() => _GamesPageState();
}

class _GamesPageState extends State<GamesPage> {
  final ExploreBloc bloc = di<ExploreBloc>();

  @override
  void initState() {
    _fetchGames();
    super.initState();
  }

  void _fetchGames({bool isLoading = true}) {
    if (isLoading == false) {
      bloc
        ..add(const FetchGamesEvent(isGamesLoading: false,type: 'outer'))
        ..add(const FetchGamesRoomEvent(isGamesRoomLoading: false))
        ..add(const FetchGamersEvent());
    } else {
      if (!bloc.state.outerReqStateGames.isLoaded) {
        bloc.add(const FetchGamesEvent(type: 'outer'));
      }
      if (!bloc.state.reqStateGamesRoom.isLoaded) {
        bloc.add(const FetchGamesRoomEvent());
      }
      if (!bloc.state.reqStateGamers.isLoaded) {
        bloc.add(const FetchGamersEvent());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<ExploreBloc, ExploreState>(
        bloc: bloc,
        builder: (context, state) {
          return _GamesTabViewBody(
            bloc: bloc,
            onRefresh: () async => _fetchGames(isLoading: false),
          );
        },
      ),
    );
  }
}
