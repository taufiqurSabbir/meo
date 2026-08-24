import 'package:general/src/core/index.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/delete_song/delete_song_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/upload_song/upload_song_bloc.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_states.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_event.dart';

class CustomItemWidget extends StatelessWidget {
  const CustomItemWidget(
      {super.key,
      required this.id,
      required this.isLiked,
      this.musicName,
      this.artistName,
      required this.index,
      required this.type,
      this.onLongPress,
      this.audioQuery});

  final bool? onLongPress;
  final bool isLiked;
  final OnAudioQuery? audioQuery;
  final int id;
  final int index;
  final String? musicName;
  final String? artistName;
  final String type;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: context.paddingSymmetric(horizontal: 10, vertical: 5),
      margin: context.paddingOnly(bottom: 15),
      decoration: BoxDecoration(
        color: const Color(0xffECF6FF),
        borderRadius: 10.radius,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 180.w,
                child: TextWidget(
                  musicName ?? '',
                  style: context.bodyMedium.bold.colorExt(
                    ColorManager.black,
                  ),
                  maxLines: 2,
                ),
              ),
            ],
          ),
          const Spacer(),

          IconButton(
            onPressed: () {
              di<UploadSongBloc>().add(FavoriteSongEvent(id: id));
            },
            icon: isLiked
                ? Icon(
                    Icons.favorite,
                    color: ColorManager.primary,
                    size: 24.sp,
                  )
                : Icon(
                    Icons.favorite_border,
                    color: ColorManager.primary,
                    size: 24.sp,
                  ),
          ),

          BlocBuilder<MusicSingleLiveBloc, MusicSingleLiveStates>(
            bloc: di<MusicSingleLiveBloc>(),
            builder: (context, state) {
              return _buildIconButton(
                isAudio: false,
                index: index,
                type: type,
                state: state,
                bloc: di<MusicSingleLiveBloc>(),
              );
            },
          ),

          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) {
                  return AnimatedDialog(
                      title: StringManager.removeSong,
                      child: const TextWidget(
                        StringManager.areYouSureDeleteMusic,
                      ),
                      onTap: () async {
                        di<DeleteSongBloc>().add(DeleteSongEvent(songId: id));
                        context.popRoute();
                      });
                },
              );
            },
            icon: Icon(
              Icons.delete,
              color: ColorManager.redAccount,
              size: 24.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required bool isAudio,
    required int index,
    required String type,
    required dynamic state,
    required dynamic bloc,
  }) {
    return IconButton(
      onPressed: () async {
        if (isAudio ? state.isPlayingSong : state.isPlayingSongInnerDialogUi) {
          if (state.nowPlaying == index) {
            await state.audioPlayer.pause();
            bloc.add(const ControlPlayingMusicEvent());
          } else {
            await state.audioPlayer.pause();
            bloc.add(const ControlPlayingMusicEvent());
            bloc.add(PlayMusicEvent(index: index, type: type));
          }
        } else {
          if (isAudio) {
            bloc.add(PlayMusicEvent(index: index, type: type));
          } else {
            bloc.add(PlayMusicEvent(index: index, type: type));
          }
        }
      },
      icon:
          ((isAudio ? state.isPlayingSong : state.isPlayingSongInnerDialogUi) &&
                  state.nowPlaying == index)
              ? Icon(Icons.pause_circle_outline,
                  color: ColorManager.primary, size: 30.sp)
              : Icon(Icons.play_circle_outline,
                  size: 30.sp, color: ColorManager.primary),
    );
  }
}
