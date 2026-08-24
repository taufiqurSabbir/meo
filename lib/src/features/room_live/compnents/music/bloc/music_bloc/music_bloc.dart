import 'dart:async';
import 'dart:math';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_event.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_states.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/upload_song/upload_song_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/view/componantes/music_player_controller.dart';
import 'package:mime/mime.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:general/src/core/index.dart';

class MusicSingleLiveBloc extends Bloc<MusicEvent, MusicSingleLiveStates> {
  Timer? _updateTimer;

  MusicSingleLiveBloc() : super(MusicSingleLiveStates(audioPlayer: AudioPlayer())) {
    on<DestroyMusicListEvent>(_destroyMusic);
    on<SetIndexSongPlayingEvent>(_setIndexMusic);
    on<PlayMusicEvent>(_playMusic);
    on<PlayRandomMusicEvent>(_playRandomMusic);
    on<ControlPlayingMusicEvent>(_controllPlayingMusic);
    on<NextAndPreviousMusicEvent>(_nextMusic);
    on<LoadMusicEvent>(_loadMusic);
    on<SetVolumeEvent>(_setVolume);
    on<SeekToPositionEvent>(_seekToPosition);
    on<MusicPlayerUpdatePositionEvent>(_musicPlayerUpdatePosition);
    on<ExitRoomMusicEvent>(_exitRoom);
    on<SetPlayMusicForReceiverEvent>(_setPlayMusicForReceiver);
    on<RepeatEvent>(_repeat);
  }

  // ---------------------- 🔹 Helpers ----------------------



  Future<void> _playSongAtIndex(int index, Emitter<MusicSingleLiveStates> emit) async {
    final url = EndPoints.getImage(state.musicList[index].url);
    Methods.printLog("music Bloc🎵 Trying to play URL: $url");

    try {
      final mimeType = lookupMimeType(url) ?? '';
      if (!mimeType.startsWith('audio')) {
        Methods.printLog("❌ Invalid audio MIME type: $mimeType for $url");
        return;
      }

      // ⏳ Stop any current playback first
      await state.audioPlayer.stop();

      // ✅ Preload the audio (buffer it before play)
      await state.audioPlayer.setSource(UrlSource(url));

      // 🔊 Then play directly (almost instant if preload worked)
      if (state.volume > 0) {
        await state.audioPlayer.resume();
        await state.audioPlayer.setVolume(state.volume);
      } else {
        await state.audioPlayer.resume();
      }

      emit(state.copyWith(
        nowPlaying: index,
        songUrl: state.musicList[index].url,
        isPlayingSongFloatAnimation: true,
        isPlayingSongInnerDialogUi: true,
      ));

      Methods.printLog(
          "music Bloc▶️ Playing song at index $index, volume=${state.volume}");
    } catch (e) {
      Methods.printLog("music Bloc❌ Failed to play song at index $index → $e");
    }
  }



  // Future<void> _playSongAtIndex(int index, Emitter<MusicSingleLiveStates> emit) async {
  //   final url = EndPoints.getImage(state.musicList[index].url);
  //   Methods.printLog("music Bloc🎵 Trying to play URL: $url");
  //
  //   try {
  //     final mimeType = lookupMimeType(url) ?? '';
  //     if (!mimeType.startsWith('audio')) {
  //       Methods.printLog("❌ Invalid audio MIME type: $mimeType for $url");
  //       return;
  //     }
  //     await state.audioPlayer.stop();
  //
  //     if (state.volume > 0) {
  //       await state.audioPlayer
  //           .play(UrlSource(url), volume: state.volume);
  //     } else {
  //       await state.audioPlayer
  //           .play(UrlSource(url),);
  //     }
  //
  //     emit(state.copyWith(
  //       nowPlaying: index,
  //       songUrl: state.musicList[index].url,
  //       isPlayingSongFloatAnimation: true,
  //       isPlayingSongInnerDialogUi: true,
  //     ));
  //     Methods.printLog(
  //         "music Bloc▶️ Playing song at index $index, volume=${state.volume}");
  //   } catch (e) {
  //     Methods.printLog("music Bloc❌ Failed to play song at index $index → $e");
  //   }
  // }

  Future<void> _fetchDurationSafe(Emitter<MusicSingleLiveStates> emit) async {
    const maxAttempts = 10;
    Duration? bestDuration;

    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      final current = await state.audioPlayer.getDuration();

      if (current != null && current > Duration.zero) {
        bestDuration = bestDuration == null || current > bestDuration
            ? current
            : bestDuration;

        await Future.delayed(const Duration(seconds: 1));
        final check = await state.audioPlayer.getDuration();

        if (check != null && check >= bestDuration) {
          emit(state.copyWith(totalDuration: check));
          return;
        }
      } else {
        await Future.delayed(const Duration(seconds: 1));
      }
    }

    emit(state.copyWith(totalDuration: bestDuration ?? Duration.zero));
  }


  Future<void> _destroyMusic(
      DestroyMusicListEvent event,
      Emitter<MusicSingleLiveStates> emit,
      ) async {
   MusicController().agoraMusicHandler(MusicAction.kill);
    await state.audioPlayer.stop();
    emit(state.copyWith(
      isPlayingSongFloatAnimation: false,
      isPlayingSongInnerDialogUi: false,
    //  volume: 50,
      totalDuration: Duration.zero,
      currentPosition: Duration.zero,
    ));
    stopUpdatingPosition();
  }


  Future<void> _setIndexMusic(SetIndexSongPlayingEvent event,
      Emitter<MusicSingleLiveStates> emit) async {
    emit(state.copyWith(nowPlaying: event.index));
  }

  Future<void> _playRandomMusic(PlayRandomMusicEvent event,
      Emitter<MusicSingleLiveStates> emit) async {
    if (state.musicList.isEmpty) return;

    await state.audioPlayer.pause();
    final randomIndex = Random().nextInt(state.musicList.length);

    await _playSongAtIndex(randomIndex, emit);
    await Future.delayed(const Duration(milliseconds: 500));

    await _fetchDurationSafe(emit);
    startUpdatingPosition();

    MusicController().agoraMusicHandler(MusicAction.play);
  }

  Future<void> _playMusic(PlayMusicEvent event,
      Emitter<MusicSingleLiveStates> emit) async {
    Methods.printLog(
        "musicBloc1 ▶️ [PlayMusicEvent] index=${event.index}, type=${event
            .type}");
    emit(state.copyWith(nowPlaying: event.index));
    Methods.printLog(
        "musicBloc2 ▶️ Preparing music list for type=${event.type}");

    // set list
    if (event.type == 'global') {
      emit(state.copyWith(
          musicList: di<UploadSongBloc>().state.musicListData));
    } else if (event.type == 'mine') {
      emit(state.copyWith(
          musicList: di<UploadSongBloc>().state.myMusicListData));
    }

    add(const LoadMusicEvent());
    await Future.delayed(const Duration(milliseconds: 500));

    Methods.printLog("musicBloc3 ▶️ Fetching duration safely...");
    await _fetchDurationSafe(emit);
    startUpdatingPosition();

    MusicController().agoraMusicHandler(MusicAction.play);
    Methods.printLog(
        "musicBloc4 ▶️ Music started, playerState=${state.audioPlayer
            .state}");
    Methods.printLog(
        "musicBloc10 url${state.musicList[state.nowPlaying].url}");
  }

  Future<void> _controllPlayingMusic(ControlPlayingMusicEvent event,
      Emitter<MusicSingleLiveStates> emit) async {
    Methods.printLog(
        "musicBloc7 ▶️ [ControlPlayingMusicEvent] toggling play/pause");

    if (state.isPlayingSongInnerDialogUi) {
      Methods.printLog("musicBloc8 ⏸️ Pausing music...");
      MusicController().agoraMusicHandler(MusicAction.pause);
      stopUpdatingPosition();
      emit(state.copyWith(isPlayingSongInnerDialogUi: false));
      Methods.printLog(
          "musicBloc9 ▶️ Paused, playerState=${state.audioPlayer.state}");
    } else {
      Methods.printLog("musicBloc10 ▶️ Resuming music...");
      Methods.printLog(
          "musicBloc10 url${state.musicList[state.nowPlaying].url}");
      MusicController().agoraMusicHandler(MusicAction.resume);
      startUpdatingPosition();
      emit(state.copyWith(
          isPlayingSongInnerDialogUi: true, isPlayingSongFloatAnimation: true));
      Methods.printLog(
          "musicBloc11 ▶️ Playing, playerState=${state.audioPlayer.state}");
    }
  }

  Future<void> _loadMusic(LoadMusicEvent event,
      Emitter<MusicSingleLiveStates> emit) async {
    Methods.printLog(
        "musicBloc12 ▶️ [LoadMusicEvent] loading song at index=${state
            .nowPlaying}");
    await _playSongAtIndex(state.nowPlaying, emit);
    Methods.printLog(
        "musicBloc13 ▶️ Song loaded, playerState=${state.audioPlayer.state}");
  }

  Future<void> _nextMusic(NextAndPreviousMusicEvent event,
      Emitter<MusicSingleLiveStates> emit) async {
    int newIndex = state.nowPlaying;

    if (event.isNext) {
      newIndex = (state.nowPlaying + 1) % state.musicList.length;
    } else {
      newIndex = (state.nowPlaying - 1 >= 0)
          ? state.nowPlaying - 1
          : state.musicList.length - 1;
    }

    await _playSongAtIndex(newIndex, emit);
    await Future.delayed(const Duration(milliseconds: 200));

    await _fetchDurationSafe(emit);
    startUpdatingPosition();

    MusicController().agoraMusicHandler(MusicAction.play);
  }


  Future<void> _setVolume(SetVolumeEvent event,
      Emitter<MusicSingleLiveStates> emit) async {
    emit(state.copyWith(volume: event.volume));
    await state.audioPlayer.setVolume(event.volume.toDouble());
  }

  Future<void> _seekToPosition(SeekToPositionEvent event,
      Emitter<MusicSingleLiveStates> emit) async {
    await state.audioPlayer.seek(event.newPosition);
    emit(state.copyWith(currentPosition: event.newPosition));
    add(MusicPlayerUpdatePositionEvent(event.newPosition));
  }

  Future<void> _musicPlayerUpdatePosition(MusicPlayerUpdatePositionEvent event,
      Emitter<MusicSingleLiveStates> emit) async {
    emit(state.copyWith(currentPosition: event.newPosition));
  }

  Future<void> _exitRoom(ExitRoomMusicEvent event,
      Emitter<MusicSingleLiveStates> emit) async {
    emit(state.copyWith(
      isPlayingSongFloatAnimation: false,
      isPlayingSongInnerDialogUi: false,
      songUrl: '',
      currentPosition: Duration.zero,
      audioPlayer: AudioPlayer(),
    ));
  }

  Future<void> _setPlayMusicForReceiver(SetPlayMusicForReceiverEvent event,
      Emitter<MusicSingleLiveStates> emit) async {
    emit(state.copyWith(isSongPlaying: event.isPlayingSong));
  }

  Future<void> _repeat(RepeatEvent event, Emitter<MusicSingleLiveStates> emit) async {
    emit(state.copyWith(repeatMusic: !state.repeatMusic));
  }

  // ---------------------- 🔹 Timer ----------------------

  void startUpdatingPosition() {
    _updateTimer?.cancel();
    bool triggered = true;

    _updateTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      final currentPosition = await state.audioPlayer.getCurrentPosition();

      if (state.audioPlayer.state == PlayerState.completed) {
        if (!state.repeatMusic && triggered) {
          triggered = false;
          add(const NextAndPreviousMusicEvent(isNext: true));
        } else if (state.repeatMusic) {
          emit(state.copyWith(isPlayingSongInnerDialogUi: false));
          add(PlayMusicEvent(index: state.nowPlaying));
        }
      }

      add(MusicPlayerUpdatePositionEvent(currentPosition ?? Duration.zero));
    });
  }

  void stopUpdatingPosition() {
    _updateTimer?.cancel();
    _updateTimer = null;
  }

  @override
  Future<void> close() {
    _updateTimer?.cancel();
    return super.close();
  }
}


