import 'package:general/src/features/room/presentation/music/bloc/music_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:general/src/core/index.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';

import 'component/music_widget.dart';
part 'widgets/custom_item_widget.dart';

class MusicPage extends StatefulWidget {
  final String ownerId;

  static bool isOpenDialog = false;
  static bool isOpenMusicPage = false;
  const MusicPage({super.key, required this.ownerId});

  @override
  State<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends State<MusicPage> {
  Future<void> getPermission() async {
    await Permission.audio.request();
  }

  @override
  void initState() {
    super.initState();
    MusicPage.isOpenDialog = true;
    getPermission();
    di<MusicAudioBloc>().add(const GetMusicAudioListEvent());
  }

  @override
  dispose() {
    super.dispose();
    MusicPage.isOpenDialog = false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.29,
      width: MediaQuery.sizeOf(context).width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15.r),
          topRight: Radius.circular(15.r),
        ),
        color: ColorManager.black,
      ),
      child: BlocBuilder<MusicAudioBloc, MusicAudioStates>(
        bloc: di<MusicAudioBloc>(),
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              state.musicesInRoom.isEmpty
                  ? Expanded(
                      child: ErrorOrEmptyWidget(
                        image: "",
                        title: StringManager.noMusic.tr(),
                        titleStyle: context.bodyLarge.w500
                            .colorExt(
                              ColorManager.white,
                            )
                            .size(18),
                        buttonColor: ColorManager.primary,
                        message: "",
                        buttonTitle: StringManager.addMusic.tr(),
                        onTap: () {
                          Navigator.pushNamed(context, Routes.musicList);
                        },
                      ),
                    )
                  : const MusicDialog()
            ],
          );
        },
      ),
    );
  }
}
