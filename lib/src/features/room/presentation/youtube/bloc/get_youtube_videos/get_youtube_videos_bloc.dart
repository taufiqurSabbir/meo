import 'dart:developer';
import 'package:general/src/features/room/presentation/room_controller.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youtube_api/youtube_api.dart';
import 'get_youtube_videos_event.dart';
import 'get_youtube_videos_state.dart';

class GetYoutubeVideosBloc extends Bloc<GetYoutubeEvent, GetYoutubeState> {
  YoutubeAPI yt = YoutubeAPI(youtubeApiKey, maxResults: 50, type: "video");
  List<YouTubeVideo> results = [];
  GetYoutubeVideosBloc() : super(GetYoutubeStateInitial()) {
    on<GetYoutubeVideoEvent>((event, emit) async {
      emit(GetYoutubeStateLoading());
    try{
      if (event.search == '') {
        results = await yt.getTrends(
          regionCode: event.regionCode,
        );
      } else {
        results = await yt.search(event.search);
      }
    }catch(e){
      log('${e}youtube videos in room');
    }
      emit(GetVideosYoutubeSuccessState(results));
    });
  }
}
