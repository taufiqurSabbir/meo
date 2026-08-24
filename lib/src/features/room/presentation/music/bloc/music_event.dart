part of 'music_bloc.dart';

abstract class MusicAudioEvent extends Equatable {
  const MusicAudioEvent();
  @override
  List<Object?> get props => [];
}

class GetMusicAudioListEvent extends MusicAudioEvent {
    final void Function()? callback;

  const GetMusicAudioListEvent({ this.callback});
}

class DestroyMusicAudioListEvent extends MusicAudioEvent {
  const DestroyMusicAudioListEvent();
}

class RepeatMusicAudioEvent extends MusicAudioEvent {
  const RepeatMusicAudioEvent();
}

class SetIndexSongPlayingEvent extends MusicAudioEvent {
  final int index;

  const SetIndexSongPlayingEvent(this.index);
  @override
  List<Object?> get props => [];
}

class DeleteMusicAudioFromCacheEvent extends MusicAudioEvent {
  final int index;

  const DeleteMusicAudioFromCacheEvent(this.index);
  @override
  List<Object?> get props => [];
}

class AddMusicAudioToCacheEvent extends MusicAudioEvent {
  final SongModel songModel;

  const AddMusicAudioToCacheEvent({required this.songModel});
  @override
  List<Object?> get props => [songModel];
}

class PlayMusicAudioEvent extends MusicAudioEvent {
  final int index;

  const PlayMusicAudioEvent({required this.index});
  @override
  List<Object?> get props => [index];
}

class ControlPlayingMusicAudioEvent extends MusicAudioEvent {
  const ControlPlayingMusicAudioEvent();
}

class LoadMusicAudioEvent extends MusicAudioEvent {
  const LoadMusicAudioEvent();
  @override
  List<Object?> get props => [];
}

class PauseMusicEvent extends MusicAudioEvent {
  const PauseMusicEvent();
}

class NextAndPreviousMusicAudioEvent extends MusicAudioEvent {
  final bool isNext;
  final bool formEndState;
  const NextAndPreviousMusicAudioEvent(
      {required this.isNext, this.formEndState = false});
  @override
  List<Object?> get props => [
        isNext,
      ];
}
