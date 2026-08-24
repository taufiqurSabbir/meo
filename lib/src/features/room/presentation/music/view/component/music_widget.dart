import 'package:awesome_ripple_animation/awesome_ripple_animation.dart';
import 'package:draggable_float_widget/draggable_float_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/room/presentation/music/bloc/music_bloc.dart';
import 'package:general/src/features/room/presentation/music/controller/music_controller.dart';
import 'package:general/src/features/room/room.dart';
import '../music_page.dart';
part '../widgets/custom_button_controller.dart';
part '../widgets/draggable_float_widget.dart';
part 'button_controller_music.dart';
part 'dialog_widget.dart';

class MusicWidget extends StatefulWidget {
  final EnterRoomModel? room;

  const MusicWidget({
    super.key,
    this.room,
  });

  @override
  State<MusicWidget> createState() => _MusicWidgetState();
}

class _MusicWidgetState extends State<MusicWidget>
    with TickerProviderStateMixin {
  final bloc = di<MusicAudioBloc>();

  @override
  void initState() {
    super.initState();
    RoomData.instance.controllerMusice = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
  }

  @override
  void dispose() {
    RoomData.instance.controllerMusice?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playStateNotifier = ZegoUIKit.instance.getMediaPlayStateNotifier();

    return ValueListenableBuilder<ZegoUIKitMediaPlayState>(
      valueListenable: playStateNotifier,
      builder: (context, state, _) {
        final show = _shouldShowMusicWidget(state);

        if (show) {
          RoomData.instance.controllerMusice?.repeat();
        } else {
          RoomData.instance.controllerMusice?.stop();
        }

        return show ? const CustmDraggableFloatWidget() : const SizedBox();
      },
    );
  }

  bool _shouldShowMusicWidget(ZegoUIKitMediaPlayState state) {
    final s = bloc.state;

    switch (state) {
      case ZegoUIKitMediaPlayState.noPlay:
        return false;

      case ZegoUIKitMediaPlayState.playing:
        return true;

      case ZegoUIKitMediaPlayState.pausing:
        return s.isIPlayerMedia;

      case ZegoUIKitMediaPlayState.playEnded:
        if (s.isIPlayerMedia) {
          final duration = s.musicesInRoom[s.nowPlaying].duration;
          final progress = ZegoUIKit().getMediaCurrentProgressNotifier().value;

          if (progress == duration || progress == duration - 1) {
            bloc.add(
              const NextAndPreviousMusicAudioEvent(
                isNext: false,
                formEndState: true,
              ),
            );
          }
          return true;
        }
        return false;

      case ZegoUIKitMediaPlayState.loadReady:
        return s.isIPlayerMedia;
    }
  }
}
