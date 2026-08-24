import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:general/reels_viewer/bloc/reels_viewer_event.dart';
import 'package:general/reels_viewer/bloc/reels_viewer_state.dart';

class ReelViewerBloc extends Bloc<ReelViewerEvent, ReelViewerState> {
  ReelViewerBloc() : super(const ReelViewerState()) {
    on<PlayReelEvent>((event, emit) {
      // event.controller.play(); 
      emit(state.copyWith(isPlaying: true));
    });

    on<PauseReelEvent>((event, emit) {
      // event.controller.pause(); 
      emit(state.copyWith(isPlaying: false));
    });
    on<ChangeActiveReelEvent>((event, emit) {
      emit(state.copyWith(activeReelIndex: event.index,reelsType: event.reelsType));
    });
    // on<PauseAllReelEvent>((event, emit) {
    //   event.controller.pause(); 
    //   emit(state.copyWith(isPlaying: false));
    // });
  }
}

