import 'package:blurrycontainer/blurrycontainer.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/music/bloc/music_bloc.dart';
import 'package:general/src/features/room/presentation/music/view/music_page.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';

part 'check_permission.dart';

class MusicListWidget extends StatefulWidget {
  const MusicListWidget({
    super.key,
  });

  @override
  _MusicListWidget createState() => _MusicListWidget();
}

class _MusicListWidget extends State<MusicListWidget> {
  late Map<String, dynamic> mapChachedMusic;
  final OnAudioQuery _audioQuery = OnAudioQuery();
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    MusicPage.isOpenMusicPage = true;
    indexMusic = di<MusicAudioBloc>().state.nowPlaying;
    LogConfig logConfig = LogConfig(logType: LogType.DEBUG);
    _audioQuery.setLogConfig(logConfig);
    checkAndRequestPermissions();
  }

  @override
  dispose() {
    super.dispose();
    MusicPage.isOpenMusicPage = false;
  }

  checkAndRequestPermissions({bool retry = false}) async {
    _hasPermission = await _audioQuery.checkAndRequest(
      retryRequest: retry,
    );
    _hasPermission ? setState(() {}) : null;
  }

  int indexMusic = 0;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MusicAudioBloc, MusicAudioStates>(
      bloc: di<MusicAudioBloc>(),
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBarWidget(
            title: StringManager.localMusic.tr(),
          ),
          body: !_hasPermission
              ? _CheckPermission(
                  onPressed: () => checkAndRequestPermissions(retry: true))
              : FutureBuilder<List<SongModel>>(
                  // Default values:
                  future: _audioQuery.querySongs(
                    sortType: null,
                    orderType: OrderType.ASC_OR_SMALLER,
                    uriType: UriType.EXTERNAL,
                    ignoreCase: true,
                  ),
                  builder: (context, item) {
                    if (item.hasError) {
                      return Text(item.error.toString());
                    }
                    if (item.data == null) {
                      return const LoadingWidget();
                    }
                    if (item.data!.isEmpty) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Center(
                            child: Image.asset(
                              AssetsManager.noData,
                              scale: 3,
                            ),
                          ),
                          10.hBox,
                          Center(
                            child: TextWidget(
                              StringManager.noMusic.tr(),
                              style: context.bodyMedium.w700
                                  .colorExt(ColorManager.blackColor),
                            ),
                          ),
                        ],
                      );
                    }
                    if (di<MusicAudioBloc>().state.isPlayingSong == true &&
                        di<MusicAudioBloc>().state.musicesInRoom.isNotEmpty) {
                      for (int i = 0; i < item.data!.length; i++) {
                        if (di<MusicAudioBloc>()
                                .state
                                .musicesInRoom[
                                    di<MusicAudioBloc>().state.nowPlaying]
                                .id ==
                            item.data![i].id) {
                          indexMusic = i;
                          break;
                        }
                      }
                    }

                    return ListView.builder(
                      itemCount: item.data!.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onLongPress: () {
                            for (int i = 0;
                                i <
                                    di<MusicAudioBloc>()
                                        .state
                                        .musicesInRoom
                                        .length;
                                i++) {
                              if (di<MusicAudioBloc>()
                                      .state
                                      .musicesInRoom[i]
                                      .id ==
                                  item.data![index].id) {
                                showDialog(
                                  context: context,
                                  builder: (_) {
                                    return AnimatedDialog(
                                        title: StringManager.removeSong.tr(),
                                        child: TextWidget(
                                          StringManager.areYouSureDeleteMusic
                                              .tr(),
                                        ),
                                        onTap: () async {
                                          di<MusicAudioBloc>().add(
                                              DeleteMusicAudioFromCacheEvent(
                                                  i));
                                          context.popRoute();
                                          if (di<MusicAudioBloc>()
                                              .state
                                              .musicesInRoom
                                              .isNotEmpty) {
                                            di<MusicAudioBloc>().add(
                                                const SetIndexSongPlayingEvent(
                                                    0));
                                          }
                                        });
                                  },
                                );

                                break;
                              }
                            }
                          },
                          child: ListTile(
                            title: Text(
                              item.data![index].title,
                              style: context.bodyMedium
                                  .colorExt(ColorManager.blackColor),
                              maxLines: 2,
                            ),
                            subtitle: Text(
                              '${StringManager.artist.tr()}: ${item.data![index].artist ?? "No Artist"} ',
                              style: context.bodyMedium.colorExt(ColorManager
                                  .blackColor
                                  .withValues(alpha: (0.7))),
                              maxLines: 1,
                            ),
                            trailing: state.musicesInRoom.contains(
                                    MusicObjectParam(
                                        duration: item.data![index].duration!,
                                        artist: item.data![index].artist ?? '',
                                        id: item.data![index].id,
                                        name: item.data![index].title,
                                        uri: item.data![index].data))
                                ? IconButton(
                                    onPressed: () async {
                                      for (int i = 0;
                                          i <
                                              di<MusicAudioBloc>()
                                                  .state
                                                  .musicesInRoom
                                                  .length;
                                          i++) {
                                        if (di<MusicAudioBloc>()
                                                .state
                                                .musicesInRoom[i]
                                                .id ==
                                            item.data![index].id) {
                                          setState(() {
                                            indexMusic = index;
                                          });
                                          if (di<MusicAudioBloc>()
                                                      .state
                                                      .isPlayingSong ==
                                                  false ||
                                              di<MusicAudioBloc>()
                                                      .state
                                                      .nowPlaying !=
                                                  i) {
                                            di<MusicAudioBloc>().add(
                                                PlayMusicAudioEvent(index: i));
                                          } else {
                                            di<MusicAudioBloc>().add(
                                                const ControlPlayingMusicAudioEvent());
                                          }
                                          // di<MusicAudioBloc>()
                                          //     .add(PlayMusicEvent(index: i));
                                          break;
                                        }
                                      }
                                    },
                                    icon: indexMusic == index &&
                                            di<MusicAudioBloc>()
                                                    .state
                                                    .isPlayingSong ==
                                                true
                                        ? Icon(
                                            Icons.pause_circle_outline,
                                            color: ColorManager.primary,
                                            size: 30.sp,
                                          )
                                        : Icon(
                                            Icons.play_circle_outline,
                                            size: 30.sp,
                                            color: ColorManager.primary,
                                          ),
                                  )
                                : InkWell(
                                    borderRadius: 15.radius,
                                    onTap: () async {
                                      di<MusicAudioBloc>().add(
                                        AddMusicAudioToCacheEvent(
                                            songModel: item.data![index]),
                                      );
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                          color: state.musicesInRoom.contains(MusicObjectParam(
                                                  duration: item
                                                      .data![index].duration!,
                                                  artist:
                                                      item.data![index].artist ??
                                                          '',
                                                  id: item.data![index].id,
                                                  name: item.data![index].title,
                                                  uri: item.data![index].data))
                                              ? ColorManager.transparent
                                              : ColorManager.transparent,
                                          borderRadius: 15.radius,
                                          border: state.musicesInRoom.contains(MusicObjectParam(
                                                  duration:
                                                      item.data![index].duration!,
                                                  artist: item.data![index].artist ?? '',
                                                  id: item.data![index].id,
                                                  name: item.data![index].title,
                                                  uri: item.data![index].data))
                                              ? Border.all(color: ColorManager.transparent)
                                              : Border.all(color: ColorManager.primary)),
                                      padding: context.paddingSymmetric(
                                          vertical: 6, horizontal: 20),
                                      child: TextWidget(
                                        state.musicesInRoom.contains(
                                                MusicObjectParam(
                                                    artist: item.data![index]
                                                            .artist ??
                                                        '',
                                                    id: item.data![index].id,
                                                    duration: item
                                                        .data![index].duration!,
                                                    name:
                                                        item.data![index].title,
                                                    uri:
                                                        item.data![index].data))
                                            ? ''
                                            : StringManager.add.tr(),
                                        style: context.bodySmall.w700
                                            .colorExt(ColorManager.primary),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                            leading: QueryArtworkWidget(
                              artworkBorder: 8.radius,
                              controller: _audioQuery,
                              id: item.data![index].id,
                              artworkFit: BoxFit.fill,
                              artworkHeight: 80.h,
                              artworkWidth: 80.w,
                              type: ArtworkType.AUDIO,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}
