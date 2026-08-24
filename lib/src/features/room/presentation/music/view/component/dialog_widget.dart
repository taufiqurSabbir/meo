part of 'music_widget.dart';

class MusicDialog extends StatefulWidget {
  const MusicDialog({super.key});

  @override
  State<MusicDialog> createState() => _MusicDialogState();
}

class _MusicDialogState extends State<MusicDialog> {
  @override
  void initState() {
    super.initState();
    MusicController.getCachedVolume().then((value) {
      MusicController.volumePer.value = value;
      ZegoUIKit().setMediaVolume(value, isSyncToRemote: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MusicAudioBloc, MusicAudioStates>(
      bloc: di<MusicAudioBloc>(),
      builder: (context, state) {
        return Container(
          width: ScreenUtil().screenWidth,
          padding: context.paddingOnly(start: 15, top: 25),
          decoration: BoxDecoration(
            borderRadius: 20.radius,
            color: ColorManager.transparent,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: context.paddingOnly(end: 8, start: 5),
                child: TextWidget(
                  state.musicesInRoom[state.nowPlaying].name.toString(),
                  style: context.bodyLarge.w600.colorExt(ColorManager.white),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              40.hBox,
              ValueListenableBuilder<int>(
                valueListenable: MusicController.volumePer,
                builder: (context, volume, _) {
                  return Row(
                    children: [
                      InkWell(
                        onTap: () {
                          MusicController.muteVolume.value =
                              !MusicController.muteVolume.value;

                          if (MusicController.muteVolume.value) {
                            ZegoUIKit().setMediaVolume(0, isSyncToRemote: true);
                          } else {
                            final value = MusicController.volumePer.value;
                            ZegoUIKit().setMediaVolume(value.toInt(),
                                isSyncToRemote: true);
                          }
                        },
                        child: ValueListenableBuilder<bool>(
                          valueListenable: MusicController.muteVolume,
                          builder: (context, isMuted, _) {
                            return Image.asset(
                              isMuted
                                  ? AssetsManager.volumeOff
                                  : AssetsManager.volume,
                              width: 30.w,
                              height: 30.h,
                              color: ColorManager.white,
                            );
                          },
                        ),
                      ),
                      5.wBox,
                      SizedBox(
                        height: 10.h,
                        width: 300.w,
                        child: SizedBox(
                          height: 10,
                          child: SliderTheme(
                            data: SliderThemeData(
                              trackHeight: 5.h,
                              thumbColor: Colors.white,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 6.0,
                              ),
                              overlayShape: SliderComponentShape.noOverlay,
                              activeTrackColor: ColorManager.primary,
                              inactiveTrackColor:
                                  Colors.white.withValues(alpha: (0.5)),
                              disabledThumbColor: Colors.white,
                              disabledActiveTrackColor: Colors.white,
                              disabledInactiveTrackColor: Colors.white,
                            ),
                            child: Stack(
                              children: [
                                ValueListenableBuilder<bool>(
                                  valueListenable: MusicController.muteVolume,
                                  builder: (context, isMuted, _) {
                                    return Slider(
                                      min: 0,
                                      max: 100,
                                      value: isMuted ? 0 : volume.toDouble(),
                                      onChanged: (double value) async {
                                        ZegoUIKit().setMediaVolume(
                                            value.toInt(),
                                            isSyncToRemote: true);
                                        MusicController.muteVolume.value =
                                            false;
                                        MusicController.volumePer.value =
                                            value.clamp(0, 100).toInt();
                                        await MusicController.cacheVolume(
                                            MusicController.volumePer.value);
                                      },
                                    );
                                  },
                                ),
                                Padding(
                                  padding: context.paddingAll(3),
                                  child: Image.asset(
                                    AssetsManager.volumeHigh,
                                    scale: 3.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      5.wBox,
                      ValueListenableBuilder<bool>(
                        valueListenable: MusicController.muteVolume,
                        builder: (context, isMuted, _) {
                          return ValueListenableBuilder<int>(
                            valueListenable: MusicController.volumePer,
                            builder: (context, value, child) => TextWidget(
                              isMuted ? '0%' : "${value.clamp(0, 100)}%",
                              style: context.bodyMedium
                                  .colorExt(ColorManager.white),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
              20.hBox,
              SizedBox(
                height: 20.h,
                width: 370.w,
                child: ValueListenableBuilder<int>(
                  valueListenable:
                      ZegoUIKit().getMediaCurrentProgressNotifier(),
                  builder: (context, progress, _) {
                    return ValueListenableBuilder<ZegoUIKitMediaPlayState>(
                      valueListenable: ZegoUIKit().getMediaPlayStateNotifier(),
                      builder: (context, playState, _) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextWidget(
                              MusicController.formatTime(progress),
                              style: context.bodyMedium
                                  .colorExt(ColorManager.white),
                            ),
                            Expanded(
                              child: SliderTheme(
                                data: SliderThemeData(
                                  trackHeight: 5.0,
                                  thumbColor: Colors.white,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 6.0,
                                  ),
                                  overlayShape: SliderComponentShape.noOverlay,
                                  activeTrackColor: ColorManager.primary,
                                  inactiveTrackColor:
                                      Colors.white.withOpacity(0.5),
                                  disabledThumbColor: Colors.white,
                                  disabledActiveTrackColor: Colors.white,
                                  disabledInactiveTrackColor: Colors.white,
                                ),
                                child:
                                    ZegoUIKitMediaPlayState.noPlay == playState
                                        ? const Slider(
                                            min: 0,
                                            max: 1,
                                            value: 0,
                                            onChanged: null,
                                          )
                                        : Slider(
                                            min: 0,
                                            max: state
                                                .musicesInRoom[state.nowPlaying]
                                                .duration
                                                .toDouble(),
                                            value: progress.toDouble(),
                                            onChanged: (double value) {
                                              ZegoUIKit().seekTo(value.toInt());
                                            },
                                          ),
                              ),
                            ),
                            TextWidget(
                              MusicController.formatTime(state
                                  .musicesInRoom[state.nowPlaying].duration),
                              style: context.bodyMedium
                                  .colorExt(ColorManager.white),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
              25.hBox,
              const _ButtonControllerMusic(),
            ],
          ),
        );
      },
    );
  }
}
