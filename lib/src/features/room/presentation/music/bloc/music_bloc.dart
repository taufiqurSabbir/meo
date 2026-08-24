import 'dart:convert';
import 'package:general/src/core/index.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

part 'music_event.dart';
part 'music_states.dart';

const allowedAudioExtensions = ['aac', 'midi', 'mp3', 'ogg', 'wav'];

bool _isValidAudio(String uri) {
  final extension = uri.split('.').last.toLowerCase();
  return allowedAudioExtensions.contains(extension);
}

class MusicAudioBloc extends Bloc<MusicAudioEvent, MusicAudioStates> {
  MusicAudioBloc() : super(const MusicAudioStates()) {
    on<GetMusicAudioListEvent>(_fetchMusicList);
    on<DestroyMusicAudioListEvent>(_destroyMusic);
    on<RepeatMusicAudioEvent>(_repeatMusic);
    on<SetIndexSongPlayingEvent>(_setIndexMusic);
    on<DeleteMusicAudioFromCacheEvent>(_deleteMusic);
    on<PlayMusicAudioEvent>(_playMusic);
    on<AddMusicAudioToCacheEvent>(_addMusic);
    on<ControlPlayingMusicAudioEvent>(_controllPlayingMusic);
    on<NextAndPreviousMusicAudioEvent>(_nextMusic);
    on<LoadMusicAudioEvent>(_loadMusice);
    on<PauseMusicEvent>(_pauseMusic);
  }

  Future<void> _fetchMusicList(
      GetMusicAudioListEvent event, Emitter<MusicAudioStates> emit) async {
    final List<MusicObjectParam> temp =
        List<MusicObjectParam>.from(state.musicesInRoom);
    final hive = HiveManager();

    var repeatMusicValue =
        await hive.getData(KeysManager.MUSIC_BOX, 'repeat_music_key');
    if (repeatMusicValue != null) {
      emit(state.copyWith(repeatMusicAudio: repeatMusicValue));
    }

    var data =
        await hive.getData(KeysManager.MUSIC_BOX, KeysManager.CACHE_MUSIC_KEY);

    List<dynamic> mapChachedMusic = [];
    if (data != null) {
      mapChachedMusic = jsonDecode(data);
    }
    if (mapChachedMusic.isNotEmpty) {
      for (int i = 0; i < mapChachedMusic.length; i++) {
        final uri = mapChachedMusic[i]['uri'] ?? '';
        if (!_isValidAudio(uri)) continue;

        MusicObjectParam musicObjectParam = MusicObjectParam(
          id: mapChachedMusic[i]['id'] ?? 0,
          artist: mapChachedMusic[i]['artist'] ?? '',
          uri: uri,
          name: mapChachedMusic[i]['name'],
          duration: mapChachedMusic[i]['duration'],
        );
        if (!state.musicesInRoom.contains(musicObjectParam)) {
          temp.add(musicObjectParam);
        }
      }
      emit(state.copyWith(musicesInRoom: temp));
    }

    var lastMusicIndex = await hive.getData(
        KeysManager.MUSIC_BOX, KeysManager.LAAT_MUSIC_INDEX_KEY);
    if (lastMusicIndex != null && temp.isNotEmpty) {
      int index = lastMusicIndex;
      emit(state.copyWith(nowPlaying: index));
    }
    if (event.callback != null) event.callback!();
  }

  Future<void> _destroyMusic(
      DestroyMusicAudioListEvent event, Emitter<MusicAudioStates> emit) async {
    await ZegoUIKit.instance.stopMedia();
    emit(
      state.copyWith(
        isIPlayerMedia: false,
        isPlayingSong: false,
      ),
    );
  }

  Future<void> _repeatMusic(
      RepeatMusicAudioEvent event, Emitter<MusicAudioStates> emit) async {
    final hive = HiveManager();
    final newRepeatValue = !state.repeatMusicAudio;
    await hive.saveData(
      KeysManager.MUSIC_BOX,
      'repeat_music_key',
      newRepeatValue,
    );
    emit(
      state.copyWith(repeatMusicAudio: newRepeatValue),
    );
  }

  Future<void> _setIndexMusic(
      SetIndexSongPlayingEvent event, Emitter<MusicAudioStates> emit) async {
    final hive = HiveManager();
    await hive.saveData(
      KeysManager.MUSIC_BOX,
      KeysManager.LAAT_MUSIC_INDEX_KEY,
      event.index,
    );
    emit(state.copyWith(nowPlaying: event.index));
  }

  Future<void> _deleteMusic(DeleteMusicAudioFromCacheEvent event,
      Emitter<MusicAudioStates> emit) async {
    add(const DestroyMusicAudioListEvent());
    List<MusicObjectParam> result =
        List<MusicObjectParam>.from(state.musicesInRoom);
    final hive = HiveManager();

    result = result..removeAt(event.index);
    emit(
      state.copyWith(
        nowPlaying: 0,
        musicesInRoom: result,
      ),
    );
    hive.saveData(
      KeysManager.MUSIC_BOX,
      KeysManager.CACHE_MUSIC_KEY,
      jsonEncode(result),
    );
  }

  Future<void> _playMusic(
      PlayMusicAudioEvent event, Emitter<MusicAudioStates> emit) async {
    final hive = HiveManager();
    await hive.saveData(
      KeysManager.MUSIC_BOX,
      KeysManager.LAAT_MUSIC_INDEX_KEY,
      event.index,
    );

    final selected = state.musicesInRoom[event.index];
    if (!_isValidAudio(selected.uri)) {
      debugPrint("Skipped: Not a valid audio file → ${selected.uri}");
      return;
    }

    if (state.isPlayingSong != true) {
      emit(
        state.copyWith(
          nowPlaying: event.index,
          isPlayingSong: true,
          isIPlayerMedia: true,
        ),
      );
      add(const LoadMusicAudioEvent());
    } else if (state.isPlayingSong && state.nowPlaying == event.index) {
      add(const DestroyMusicAudioListEvent());
      emit(state.copyWith(nowPlaying: null));
    } else if (state.isPlayingSong && state.nowPlaying != event.index) {
      emit(state.copyWith(nowPlaying: event.index));
      add(const LoadMusicAudioEvent());
    }
  }

  Future<void> _nextMusic(NextAndPreviousMusicAudioEvent event,
      Emitter<MusicAudioStates> emit) async {
    if (event.formEndState) {
      if (state.repeatMusicAudio) {
        add(const LoadMusicAudioEvent());
      } else {
        if ((state.nowPlaying + 1) >= state.musicesInRoom.length) {
          emit(state.copyWith(nowPlaying: 0));
        } else {
          emit(state.copyWith(nowPlaying: state.nowPlaying + 1));
        }
        add(const LoadMusicAudioEvent());
      }
    } else if (event.isNext == true) {
      if (state.nowPlaying + 1 == state.musicesInRoom.length) {
        emit(state.copyWith(nowPlaying: 0));
      } else if (state.nowPlaying + 1 < state.musicesInRoom.length) {
        emit(
          state.copyWith(nowPlaying: state.nowPlaying + 1),
        );
      }
      add(const LoadMusicAudioEvent());
    } else {
      if ((state.nowPlaying - 1) > -1) {
        emit(state.copyWith(nowPlaying: state.nowPlaying - 1));
      } else {
        emit(state.copyWith(nowPlaying: state.musicesInRoom.length - 1));
      }
      add(const LoadMusicAudioEvent());
    }
    final hive = HiveManager();
    await hive.saveData(
      KeysManager.MUSIC_BOX,
      KeysManager.LAAT_MUSIC_INDEX_KEY,
      state.nowPlaying,
    );
  }

  Future<void> _addMusic(
      AddMusicAudioToCacheEvent event, Emitter<MusicAudioStates> emit) async {
    final List<MusicObjectParam> result =
        List<MusicObjectParam>.from(state.musicesInRoom);
    final hive = HiveManager();

    if (!_isValidAudio(event.songModel.data)) {
      debugPrint("Skipped: Not a valid audio file → ${event.songModel.data}");
      return;
    }

    if (!state.musicesInRoom.any((model) => model.id == event.songModel.id)) {
      result.add(
        MusicObjectParam(
          artist: event.songModel.artist ?? '',
          id: event.songModel.id,
          duration: event.songModel.duration!,
          name: event.songModel.title,
          uri: event.songModel.data,
        ),
      );
      emit(state.copyWith(musicesInRoom: result));
      hive.saveData(
        KeysManager.MUSIC_BOX,
        KeysManager.CACHE_MUSIC_KEY,
        jsonEncode(result),
      );
    }
  }

  Future<void> _controllPlayingMusic(ControlPlayingMusicAudioEvent event,
      Emitter<MusicAudioStates> emit) async {
    if (state.isPlayingSong == true) {
      await ZegoUIKit.instance.pauseMedia();
      emit(state.copyWith(
        isPlayingSong: false,
      ));
    } else {
      await ZegoUIKit.instance.resumeMedia();
      emit(state.copyWith(isPlayingSong: true));
    }
  }

  Future<void> _pauseMusic(
      PauseMusicEvent event, Emitter<MusicAudioStates> emit) async {
    await ZegoUIKit.instance.pauseMedia();
    emit(state.copyWith(
      isPlayingSong: false,
    ));
  }

  Future<void> _loadMusice(
      LoadMusicAudioEvent event, Emitter<MusicAudioStates> emit) async {
    final current = state.musicesInRoom[state.nowPlaying];

    if (!_isValidAudio(current.uri)) {
      debugPrint("Skipped: Invalid audio file → ${current.uri}");
      return;
    }

    emit(state.copyWith(
      isIPlayerMedia: true,
      isPlayingSong: true,
    ));
    ZegoUIKitPrebuiltLiveAudioRoomController()
        .media
        .play(filePathOrURL: current.uri);

    ZegoUIKit.instance.getMediaCurrentProgressNotifier().value = 0;
  }
}
