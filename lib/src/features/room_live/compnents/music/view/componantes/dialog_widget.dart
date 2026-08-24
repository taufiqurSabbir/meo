import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_event.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_states.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'music_player_controller.dart';

class MusicDialog extends StatefulWidget {
  const MusicDialog({super.key});

  @override
  State<MusicDialog> createState() => MusicDialogState();
}

class MusicDialogState extends State<MusicDialog> {
  MusicSingleLiveBloc musicBloc = di<MusicSingleLiveBloc>();

  void _pauseMusic() async {
    if (musicBloc.state.isPlayingSongInnerDialogUi) {
      await musicBloc.state.audioPlayer.pause();
    } else {
      await musicBloc.state.audioPlayer.resume();
    }
    musicBloc.add(const ControlPlayingMusicEvent());
  }

  void _seekMusic(double seconds) async {
    musicBloc.add(SeekToPositionEvent(Duration(seconds: seconds.toInt())));
  }

  void _playBack() {
    musicBloc.state.audioPlayer.pause();
    musicBloc.add(const NextAndPreviousMusicEvent(isNext: false));
  }

  void _playNext() {
    musicBloc.state.audioPlayer.pause();
    musicBloc.add(const NextAndPreviousMusicEvent(isNext: true));
  }

  void _repeat() {
    musicBloc.add(const RepeatEvent());
  }

  Future<void> _loadVolume() async {
    musicBloc.state.audioPlayer.setVolume(musicBloc.state.volume / 100);
  }

  Future<void> _saveVolume(double volume) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('music_volume', volume);
  }

  @override
  void initState() {
    super.initState();

    _loadVolume();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MusicSingleLiveBloc, MusicSingleLiveStates>(
      bloc: musicBloc,
      builder: (context, state) => _buildDialog(state),
    );
  }

  Widget _buildDialog(dynamic state) {
    final currentMusic = state.musicList[state.nowPlaying ?? 0];

    return Container(
      height: 320.h,
      width: ScreenUtil().screenWidth,
      padding: context.paddingAll(40),
      decoration: BoxDecoration(
        borderRadius: 20.radius,
        color: ColorManager.transparent,
        image: DecorationImage(
          image: AssetImage(AssetsManager.backgroundMusicDialog),
          fit: BoxFit.fill,
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            10.hBox,

            /// Music Info Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(CupertinoIcons.music_note,
                    color: Colors.white, size: 30.sp),
                SizedBox(
                  width: ScreenUtil().screenWidth - 140.w,
                  child: Text(
                    currentMusic.name,
                    style: TextStyle(color: Colors.white, fontSize: 16.sp),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            /// Music Seek Slider
            Slider(
              min: 0,
              max: state.totalDuration.inSeconds.toDouble(),
              value: state.currentPosition.inSeconds
                  .clamp(0, state.totalDuration.inSeconds)
                  .toDouble(),
              onChanged: (value) => _seekMusic(value),
              onChangeEnd: (_) =>
                  MusicController().agoraMusicHandler(MusicAction.seekTo),
              activeColor: ColorManager.primary,
              inactiveColor: Colors.white.withOpacity(0.5),
            ),

            /// Volume Slider
            Row(
              children: [
                const Icon(CupertinoIcons.speaker_1_fill, color: Colors.white),
                Expanded(
                  child: Slider(
                    min: 0,
                    max: 100,
                    value: state.volume,
                    onChanged: (value) {
                      musicBloc.state.audioPlayer.setVolume(value / 100);
                      musicBloc.add(SetVolumeEvent(value));
                    },
                    onChangeEnd: (value) {
                      _saveVolume(value);
                      musicBloc.add(SetVolumeEvent(value));
                      MusicController().agoraMusicHandler(MusicAction.volume);
                    },
                    activeColor: ColorManager.primary,
                    inactiveColor: Colors.white.withOpacity(0.5),
                  ),
                ),
                const Icon(CupertinoIcons.speaker_3_fill, color: Colors.white),
              ],
            ),

            /// Control Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(CupertinoIcons.backward_fill,
                      color: Colors.white, size: 30),
                  onPressed: _playBack,
                ),
                IconButton(
                    icon: Icon(
                      state.isPlayingSongInnerDialogUi
                          ? CupertinoIcons.pause_fill
                          : CupertinoIcons.play_fill,
                      color: Colors.white,
                      size: 40,
                    ),
                    onPressed: _pauseMusic),
                IconButton(
                  icon: const Icon(CupertinoIcons.forward_fill,
                      color: Colors.white, size: 30),
                  onPressed: _playNext,
                ),
                IconButton(
                  icon: Icon(
                    CupertinoIcons.arrow_2_circlepath,
                    color:
                        state.repeatMusic ? ColorManager.primary : Colors.white,
                    size: 30,
                  ),
                  onPressed: _repeat,
                ),
                IconButton(
                  icon: const Icon(CupertinoIcons.shuffle,
                      color: Colors.white, size: 30),
                  onPressed: () => musicBloc.add(const PlayRandomMusicEvent()),
                ),
                IconButton(
                  icon: const Icon(Icons.exit_to_app,
                      color: Colors.white, size: 30),
                  onPressed: () {
                    musicBloc.add(const DestroyMusicListEvent());
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
            10.hBox,
          ],
        ),
      ),
    );
  }
}
