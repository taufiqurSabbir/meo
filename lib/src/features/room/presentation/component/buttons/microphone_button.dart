import 'package:permission_handler/permission_handler.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';
import '../../../../../core/index.dart';

class MicrophoneButton extends StatelessWidget {
  const MicrophoneButton({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable:
          ZegoUIKit().getMicrophoneStateNotifier(ZegoUIKit().getLocalUser().id),
      builder: (BuildContext context, bool valueNotifier, Widget? child) {
        return InkWell(
          onTap: () {
            final targetState = !valueNotifier;
            if (targetState) {
              requestPermission(Permission.microphone);
            }
            ZegoUIKit().turnMicrophoneOn(
              targetState,
              muteMode: true,
            );
          },
          child: CircleAvatar(
            radius: 19.5.r,
            backgroundColor: Colors.white.withOpacity(.1),
            child: Icon(
              valueNotifier ? Icons.mic : Icons.mic_off,
              color: Colors.white,
              size: 24.sp,
            ),
          ),
        );
      },
    );
  }
}
