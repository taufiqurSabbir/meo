import 'package:general/src/core/index.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_bloc.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

class MusicController {
  // Private constructor
  MusicController._privateConstructor();

  // Single instance of the class
  static final MusicController _instance =
      MusicController._privateConstructor();

  // Factory constructor to return the same instance
  factory MusicController() {
    return _instance;
  }

  // dynamic get currentMusicBloc => MainController.streamType.value == "audio"
  //     ? di<MusicAudioBloc>()
  //     : di<MusicSingleLiveBloc>();

  // Method to handle music actions
  void agoraMusicHandler(MusicAction action) {
    final bloc = di<MusicSingleLiveBloc>();

    MainController().musicController(
      action: action.toString(),
      roomId: 'channel1',
      volume: bloc.state.volume,
      position: bloc.state.currentPosition,
      songName: bloc.state.songUrl ?? '',
    );
  }
}
