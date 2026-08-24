import 'package:floating/floating.dart';
import 'package:flutter/material.dart';
import 'package:general/src/features/layout/view/layout_page.dart';
import 'package:general/src/features/room/room.dart';

class PipWidget extends StatelessWidget {
  final Widget normalPage;
  const PipWidget({super.key, required this.normalPage});

  @override
  Widget build(BuildContext context) {
    return PiPSwitcher(
      floating: ZegoUIKitPrebuiltLiveAudioRoomController().pip.private.floating,
      childWhenDisabled: normalPage,
      childWhenEnabled: ZegoScreenUtilInit(
        designSize: const Size(750, 1334),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          if (LayoutPage.isKeepInRoom.value == true) {
            return ZegoLiveAudioRoomPipController.instance.pipPage ??
                const SizedBox.shrink();
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
