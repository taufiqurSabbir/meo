import 'package:general/src/core/index.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/upload_song/upload_song_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/view/widgets/music_tab_bar.dart';
import 'package:general/src/features/room_live/compnents/music/view/widgets/music_tab_bar_view.dart';
import 'package:permission_handler/permission_handler.dart';

class MusicSingleLivePage extends StatefulWidget {
  const MusicSingleLivePage({super.key});

  @override
  State<MusicSingleLivePage> createState() => _MusicSingleLivePageState();
}

class _MusicSingleLivePageState extends State<MusicSingleLivePage>
    with SingleTickerProviderStateMixin {
  late TabController controller;
  @override
  void initState() {
    getPermission();
    if (!di<UploadSongBloc>().state.myMusicListRequestState.isLoaded) {
      di<UploadSongBloc>().add(const GetMyMusicEvent());
    }
    super.initState();
    controller = TabController(length: 2, vsync: this);
    controller.addListener(
      () {
        if (!di<UploadSongBloc>().state.musicListRequestState.isLoaded) {
          di<UploadSongBloc>().add(const GetMusicEvent());
        }
        if (!di<UploadSongBloc>().state.myMusicListRequestState.isLoaded) {
          di<UploadSongBloc>().add(const GetMyMusicEvent());
        }
      },
    );
  }

  Future<void> getPermission() async {
    await Permission.audio.request();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DefaultTabController(
        length: 1,
        child:Column(
          children: [
            40.hBox,
            MusicTabBar(controller: controller),
            Expanded(child: MusicTabBarView(controller: controller)),
          ],
        ),
      ),
    );
  }
}
