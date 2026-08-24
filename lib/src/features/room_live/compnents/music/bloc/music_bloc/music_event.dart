import 'package:general/src/core/index.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';

abstract class MusicEvent extends Equatable {
  const MusicEvent();

  @override
  List<Object?> get props => [];
}

class DestroyMusicListEvent extends MusicEvent {
  const DestroyMusicListEvent();
}

class SetIndexSongPlayingEvent extends MusicEvent {
  final int index;

  const SetIndexSongPlayingEvent(this.index);

  @override
  List<Object?> get props => [index];
}

class AddMusicToCacheEvent extends MusicEvent {
  final SongModel songModel;

  const AddMusicToCacheEvent({required this.songModel});

  @override
  List<Object?> get props => [songModel];
}

class PlayMusicEvent extends MusicEvent {
  final int index;
  final String? type;

  const PlayMusicEvent({
    required this.index,
    this.type,
  });

  @override
  List<Object?> get props => [index];
}

class PlayRandomMusicEvent extends MusicEvent {
  const PlayRandomMusicEvent();

  @override
  List<Object?> get props => [];
}

class ControlPlayingMusicEvent extends MusicEvent {
  const ControlPlayingMusicEvent();
}

class LoadMusicEvent extends MusicEvent {
  const LoadMusicEvent();
}

class SetVolumeEvent extends MusicEvent {
  final double volume;

  const SetVolumeEvent(this.volume);

  @override
  List<Object?> get props => [volume];
}

class MusicPlayerUpdatePositionEvent extends MusicEvent {
  final Duration newPosition;

  const MusicPlayerUpdatePositionEvent(this.newPosition);

  @override
  List<Object?> get props => [newPosition];
}

class SeekToPositionEvent extends MusicEvent {
  final Duration newPosition;

  const SeekToPositionEvent(this.newPosition);

  @override
  List<Object?> get props => [newPosition];
}

class NextAndPreviousMusicEvent extends MusicEvent {
  final bool isNext;
  final bool fromEndState;

  const NextAndPreviousMusicEvent(
      {required this.isNext, this.fromEndState = false});

  @override
  List<Object?> get props => [isNext, fromEndState];
}

class RepeatEvent extends MusicEvent {
  const RepeatEvent();

  @override
  List<Object?> get props => [];
}

class ExitRoomMusicEvent extends MusicEvent {
  const ExitRoomMusicEvent();

  @override
  List<Object?> get props => [];
}

class SetPlayMusicForReceiverEvent extends MusicEvent {
  final bool isPlayingSong;

  const SetPlayMusicForReceiverEvent(this.isPlayingSong);

  @override
  List<Object?> get props => [isPlayingSong];
}
