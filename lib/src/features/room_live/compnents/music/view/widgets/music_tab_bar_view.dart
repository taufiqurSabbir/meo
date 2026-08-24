import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room/domain/entities/music_url.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/upload_song/upload_song_bloc.dart';

import 'custom_item_widget.dart';

class MusicTabBarView extends StatelessWidget {
  final TabController controller;
  const MusicTabBarView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UploadSongBloc, UploadSongState>(
      bloc: di<UploadSongBloc>(),
      builder: (context, state) {
        return TabBarView(
          controller: controller,
          children: [
            MyMusicView(state: state),
            FavoriteMusicView(state: state),
          ],
        );
      },
    );
  }
}

class MusicListView extends StatelessWidget {
  final String type;
  final List<MusicUrlEntity> musicList;
  final RequestState requestState;

  const MusicListView({
    super.key,
    required this.type,
    required this.musicList,
    required this.requestState,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: HandlingDataWidget(
        reqState: requestState,
        title: 'No music',
        subTitle: 'No music available',
        child: ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: musicList.length,
          shrinkWrap: true,
          itemBuilder: (context, index) {
            return CustomItemWidget(
              isLiked:  musicList[index].isLiked,
              index: index,
              id: musicList[index].id,
              musicName: musicList[index].name,
              artistName: '',
              onLongPress: true,
              type: type,
            );
          },
        ),
      ),
    );
  }
}

class MyMusicView extends StatelessWidget {
  final UploadSongState state;
  const MyMusicView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 20.h),
          MusicListView(
            type: 'mine',
            musicList: state.myMusicListData,
            requestState: state.myMusicListRequestState,
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
class FavoriteMusicView extends StatelessWidget {
  final UploadSongState state;
  const FavoriteMusicView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 20.h),
          MusicListView(
            type: 'mine',
            musicList: state.favoriteListData,
            requestState: state.myMusicListRequestState,
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
