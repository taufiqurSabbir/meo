import 'package:audioplayers/audioplayers.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/domain/entities/music_url.dart';

class MusicSingleLiveStates extends Equatable {
  final bool isSongPlaying;
  final bool isPlayingSongFloatAnimation;
  final bool isPlayingSongInnerDialogUi;
  final List<MusicUrlEntity> musicList;
  final bool repeatMusic;
  final bool isNext;
  final int nowPlaying;
  final AudioPlayer audioPlayer;
  final double volume;
  final Duration currentPosition;
  final Duration totalDuration;
  final String? songUrl;
  final String? type;

  const MusicSingleLiveStates({
    this.musicList = const [],
    this.isSongPlaying = false,
    this.isPlayingSongFloatAnimation = false,
    this.isPlayingSongInnerDialogUi = false,
    this.isNext = false,
    this.repeatMusic = false,
    this.nowPlaying = 0,
    this.volume = 50.0,
    this.currentPosition = Duration.zero,
    this.totalDuration = Duration.zero,
    this.songUrl = '',
    this.type = "global",
    required this.audioPlayer,
  });

  MusicSingleLiveStates copyWith(
      {bool? isSongPlaying,
      bool? isNext,
      bool? isPlayingSongFloatAnimation,
      bool? isPlayingSongInnerDialogUi,
      List<MusicUrlEntity>? musicList,
      bool? repeatMusic,
      int? nowPlaying,
      double? volume,
      Duration? currentPosition,
      Duration? totalDuration,
      String? songUrl,String? type,
        AudioPlayer? audioPlayer,
      }) {
    return MusicSingleLiveStates(
      isNext: isNext ?? this.isNext,
      isSongPlaying: isSongPlaying ?? this.isSongPlaying,
      isPlayingSongFloatAnimation: isPlayingSongFloatAnimation ?? this.isPlayingSongFloatAnimation,
      musicList: musicList ?? this.musicList,
      repeatMusic: repeatMusic ?? this.repeatMusic,
      nowPlaying: nowPlaying ?? this.nowPlaying,
      currentPosition: currentPosition ?? this.currentPosition,
      totalDuration: totalDuration ?? this.totalDuration,
      volume: volume ?? this.volume,
      isPlayingSongInnerDialogUi: isPlayingSongInnerDialogUi ?? this.isPlayingSongInnerDialogUi,
      songUrl: songUrl ?? this.songUrl,
      type: type ?? this.type,
      audioPlayer: audioPlayer??this.audioPlayer,
    );
  }

  @override
  List<Object?> get props =>
      [
        isSongPlaying,
        isPlayingSongFloatAnimation,
        musicList,
        repeatMusic,
        nowPlaying,
        isNext,
        audioPlayer,
        totalDuration,
        currentPosition,
        volume,
        isPlayingSongInnerDialogUi,
        songUrl,type
      ];
}
