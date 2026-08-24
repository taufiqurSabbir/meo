part of 'music_widget.dart';

class _ButtonControllerMusic extends StatelessWidget {
  const _ButtonControllerMusic();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MusicAudioBloc, MusicAudioStates>(
      bloc: di<MusicAudioBloc>(),
      builder: (context, state) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InkWell(
              onTap: () async {
                di<MusicAudioBloc>().add(const RepeatMusicAudioEvent());
              },
              child: Image.asset(
                AssetsManager.groupMusic,
                scale: 2.5,
                color: state.repeatMusicAudio ? ColorManager.yellow : null,
              ),
            ),
            _CustomButtonController(
              onTap: () async {
                di<MusicAudioBloc>()
                    .add(const NextAndPreviousMusicAudioEvent(isNext: false));
              },
              image: AssetsManager.previousMusic,
              scale: 1.5,
            ),
            InkWell(
              onTap: () async {
                if (HomePage.isConnectToInternet) {
                  if (ZegoUIKit.instance.getMediaPlayStateNotifier().value ==
                      ZegoUIKitMediaPlayState.noPlay) {
                    di<MusicAudioBloc>().add(
                      PlayMusicAudioEvent(
                        index: di<MusicAudioBloc>().state.nowPlaying,
                      ),
                    );
                    MusicController.muteVolume.value = false;
                  } else {
                    di<MusicAudioBloc>()
                        .add(const ControlPlayingMusicAudioEvent());
                  }
                } else {
                  Methods.showToast(
                    context,
                    message: StringManager.internetConnection.tr(),
                    isError: true,
                  );
                }
              },
              child: Container(
                  padding: context.paddingAll(8),
                  decoration: const BoxDecoration(
                    color: ColorManager.white,
                    shape: BoxShape.circle,
                  ),
                  child: state.isPlayingSong
                      ? const Icon(
                          Icons.pause,
                          color: Color(0xff8897fc),
                          size: 30,
                        )
                      : const Icon(
                          Icons.play_arrow,
                          color: Color(0xff8897fc),
                          size: 30,
                        )),
            ),
            _CustomButtonController(
              onTap: () async {
                di<MusicAudioBloc>()
                    .add(const NextAndPreviousMusicAudioEvent(isNext: true));
              },
              image: AssetsManager.nextMusic,
              scale: 1.5,
            ),
            Container(
              margin: context.paddingOnly(end: 5),
              child: _CustomButtonController(
                onTap: () => context.pushNamedRoute(
                  Routes.musicList,
                ),
                image: AssetsManager.musicFilter,
                scale: 2,
              ),
            ),
          ],
        );
      },
    );
  }
}
