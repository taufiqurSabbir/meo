import 'dart:ui';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

class MutedWidget extends StatefulWidget {
  const MutedWidget({super.key});

  @override
  State<MutedWidget> createState() => _MutedWidgetState();
}

class _MutedWidgetState extends State<MutedWidget> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ImageViewWidget(
          url: RoomData.instance.room.roomCover ??
              RoomData.instance.room.ownerImage ??
              '',
          boxFit: BoxFit.cover,
          width: ScreenUtil().screenWidth,
          height: ScreenUtil().screenHeight,
        ),
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: Colors.black.withOpacity(0.3),
            width: ScreenUtil().screenWidth,
            height: ScreenUtil().screenHeight,
          ),
        ),
        Positioned(
          top: 150.h,
          child: SizedBox(
            width: ScreenUtil().screenWidth,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  alignment: AlignmentDirectional.center,
                  children: [
                    ValueListenableBuilder(
                      valueListenable: MainController.mutedAudioUsers,
                      builder: (context, value, child) {
                        return value.contains(RoomData.instance.room.ownerId)
                            ? const SizedBox()
                            : ShowSVGA(
                                svgaAssetPath: AssetsManager.soundWaves,
                                width: 170,
                                height: 170,
                              );
                      },
                    ),
                    ImageViewWidget(
                      url: RoomData.instance.room.roomCover ??
                          RoomData.instance.room.ownerImage ??
                          '',
                      boxFit: BoxFit.cover,
                      width: 120,
                      height: 120,
                      radius: 60,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
