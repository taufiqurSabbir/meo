part of 'music_bloc.dart';

class MusicAudioStates extends Equatable {
  final bool isIPlayerMedia;
  final bool isPlayingSong;
  final List<MusicObjectParam> musicesInRoom;
  final bool repeatMusicAudio;
  final bool isNext;
  final int nowPlaying;

  const MusicAudioStates({
    this.musicesInRoom = const [],
    this.isIPlayerMedia = false,
    this.isPlayingSong = false,
    this.isNext = false,
    this.repeatMusicAudio = false,
    this.nowPlaying = 0,
  });

  MusicAudioStates copyWith({
    bool? isIPlayerMedia,
    bool? isNext,
    bool? isPlayingSong,
    List<MusicObjectParam>? musicesInRoom,
    bool? repeatMusicAudio,
    int? nowPlaying,
  }) {
    return MusicAudioStates(
      isNext: isNext ?? this.isNext,
      isIPlayerMedia: isIPlayerMedia ?? this.isIPlayerMedia,
      isPlayingSong: isPlayingSong ?? this.isPlayingSong,
      musicesInRoom: musicesInRoom ?? this.musicesInRoom,
      repeatMusicAudio: repeatMusicAudio ?? this.repeatMusicAudio,
      nowPlaying: nowPlaying ?? this.nowPlaying,
    );
  }

  @override
  List<Object?> get props => [
        isIPlayerMedia,
        isPlayingSong,
        musicesInRoom,
        repeatMusicAudio,
        nowPlaying,
        isNext,
      ];
}
