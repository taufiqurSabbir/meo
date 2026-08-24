import 'package:general/src/features/games/domain/entities/game_entity.dart';
import 'package:general/src/features/games/games.dart';
import 'package:general/src/features/room/presentation/component/games/baishun_game_web_view.dart';
import 'package:general/src/features/room/presentation/component/games/leader_cc_game_web_view_screen.dart';
// import 'package:general/src/features/room/presentation/component/games/old_games_web_view.dart';
import 'package:general/src/features/room/presentation/manager/open_game_manager/open_game_bloc.dart';
import 'package:general/src/features/room/presentation/manager/open_game_manager/open_game_event.dart';
import 'package:general/src/features/room/room.dart';
import 'game_view_item.dart';

class GamesView extends StatefulWidget {
  final String roomId;
  final bool? isFull;

  const GamesView({
    super.key,
    this.isFull = false,
    required this.roomId,
  });

  @override
  State<GamesView> createState() => _GamesViewState();
}

class _GamesViewState extends State<GamesView> {
  @override
  void initState() {
    if (!di<ExploreBloc>().state.innerReqStateGames.isLoaded) {
      di<ExploreBloc>().add(const FetchGamesEvent(type: 'inner'));
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 520.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorManager.black,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(15.r),
          topLeft: Radius.circular(15.r),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          20.hBox,
          Padding(
            padding: context.paddingOnly(top: 8, start: 15, bottom: 15),
            child: TextWidget(
              StringManager.entertainment,
              style: context.bodyLarge.colorExt(ColorManager.whiteColor).w600,
            ),
          ),
          BlocBuilder<ExploreBloc, ExploreState>(
            bloc: di<ExploreBloc>(),
            builder: (context, state) {
              final List<GameDataEntity> dynamicGames = [
                ...state.innerGames?.miniGames ?? []
              ];

              final List<GameDataEntity> combinedGames = [...dynamicGames];

              switch (state.innerReqStateGames) {
                case RequestState.loading:
                  return const Center(
                    child: LoadingView(isLoadingCenter: true),
                  );

                case RequestState.error:
                  return Expanded(
                    child: Column(
                      children: [
                        _buildGamesGrid(combinedGames, state),
                        ErrorView(
                          onTap: () => di<ExploreBloc>().add(
                            const FetchGamesEvent(type: 'inner'),
                          ),
                        ),
                      ],
                    ),
                  );

                case RequestState.loaded:
                  return _buildGamesGrid(combinedGames, state);
                case RequestState.offline:
                case RequestState.empty:
                case RequestState.idle:
                case RequestState.ban_user:
                  return const SizedBox.shrink();
              }
            },
          ),
        ],
      ),
    );
  }

  void openGame({
    required String token,
    required String url,
    required String channel,
    required double hight,
    required double highSafety,
    required int mode,
    required int gsp,
    required int appId,
    required int type,
    required int inRoom,
  }) {
    showModalBottomSheet<void>(
      context: navKey.currentState!.context,
      isDismissible: false,
      isScrollControlled: true,
      enableDrag: false,
      elevation: 0,
      barrierColor: ColorManager.transparent,
      backgroundColor: ColorManager.transparent,
      builder: (_) {
        if (type == 3) {
          // Leader CC Game
          String uid = '${MyDataModel.getInstance().id}';
          String token = Methods.getUserToken();
          final lang = Methods.getLang();

          final langMap = {
            'en': 'en-US',
            'ar': 'ar-SA',
            'tr': 'tr-TR',
            'hi': 'hi-IN',
            'ur': 'ur-PK',
          };

          String langCode = langMap[lang] ?? 'en-US';
          String roomId = '${MyDataModel.getInstance().myRoomData?.id}';
          String gameURL =
              '$url&uid=$uid&token=$token&roomid=$roomId&lang=$langCode';
          final screenMode = inRoom == 2
              ? "hd"
              : inRoom == 1
                  ? "full"
                  : "half";

          return LeaderCCGameWebViewScreen(
            gameUrl: gameURL,
            screenMode: screenMode,
          );
        } else if (type == 2) {
          return SizedBox(
            height: mode == 0
                ? highSafety
                : mode == 3
                    ? MediaQuery.of(navKey.currentState!.context).size.height
                    : (MediaQuery.of(navKey.currentState!.context).size.height *
                        hight),
            child: BaishunGameWebViewScreen(
              token: token,
              userId: MyDataModel.getInstance().id?.toString() ?? "",
              url: url,
              gsp: gsp,
              appChannel: channel,
              appId: appId,
              gameMode: mode == 0 ? "2" : "3",
              roomId: widget.roomId,
            ),
          );
        } else {
          return const SizedBox();
        }
      },
    ) /* .then((value) => ForegroundWidget.openGames.value = false) */;
  }

  // void joinToGames(int index, String url) async {
  //   String token = Methods.getUserToken();

  //   showModalBottomSheet<void>(
  //     context: context,
  //     isDismissible: false,
  //     enableDrag: false,
  //     backgroundColor: Colors.black,
  //     builder: (BuildContext context) {
  //       return SizedBox(
  //         height: MediaQuery.of(context).size.width,
  //         child: WebViewInRoom(
  //           url: '$url$token',
  //         ),
  //       );
  //     },
  //   );
  // }

  Widget _buildGamesGrid(List<GameDataEntity> games, ExploreState state) {
    return Expanded(
      child: GridView.builder(
        shrinkWrap: true,
        padding: context.paddingSymmetric(horizontal: 10),
        itemCount: games.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          childAspectRatio: 0.70,
        ),
        itemBuilder: (context, index) {
          final game = games[index];
          return InkWell(
            onTap: () {
              di<OpenGameBloc>().add(OpenGameEvent(id: game.id ?? -1));
              Navigator.pop(navKey.currentState!.context);

              // if (game.webViewConfig ?? false) {
              String token = Methods.getUserToken();
              ForegroundWidget.openGames.value = true;
              if (game.url?.isEmpty == true) return;

              openGame(
                token: token,
                gsp: state.innerGames?.credentials?.gsp ?? 201,
                url: game.url.toString(),
                channel: state.innerGames?.credentials?.baishunChannel ?? "",
                appId: int.tryParse(
                        state.innerGames?.credentials?.baishunAppId ?? "1") ??
                    1,
                hight: game.high?.toDouble() == 0.0
                    ? 0.75
                    : (game.high?.toDouble() ?? 0.0),
                highSafety: game.highSafety?.toDouble() == 0.0
                    ? MediaQuery.of(context).size.width
                    : (game.highSafety?.toDouble() ?? 0),
                mode: widget.isFull ?? false ? 3 : game.inRoom ?? 1,
                type: game.type ?? 0,
                inRoom: game.inRoom ?? 0,
              );
              // } else {
              //   /* joinToGames(index, game.url ?? ''); */
              // }
            },
            child: GamesViewItem(
              img: (game.isStatic ?? false)
                  ? game.image
                  : EndPoints.getImage(game.image),
              title: game.name ?? '',
              isHot: game.isHot ?? 0,
              isAsset: game.isStatic ?? false,
            ),
          );
        },
      ),
    );
  }
}
