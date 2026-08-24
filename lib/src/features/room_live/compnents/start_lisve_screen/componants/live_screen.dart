import 'dart:io';
import 'dart:ui';
import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/start_lisve_screen/widgets/action_menu.dart';
import 'package:general/src/features/room_live/compnents/start_lisve_screen/widgets/live_stream_top_section.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';

class LiveVideoScreen extends StatelessWidget {
  final String roomIntro;
  final String roomImage;
  const LiveVideoScreen({
    super.key,
    required this.roomIntro,
    required this.roomImage,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: MainController.mutedVideoUsers,
      builder: (context, value, child) {
        bool isCameraOff = value.contains(MyDataModel.getInstance().id);
        return Stack(
          children: [
            isCameraOff
                ? BlocBuilder<CreateRoomBloc, CreateRoomStates>(
                    bloc: di<CreateRoomBloc>(),
                    builder: (context, state) {
                      return Stack(
                        alignment: AlignmentDirectional.center,
                        children: [
                          state.image == null
                              ? ImageViewWidget(
                                  url: roomImage,
                                  boxFit: BoxFit.cover,
                                  width: ScreenUtil().screenWidth,
                                  height: ScreenUtil().screenHeight,
                                )
                              : Container(
                                  width: ScreenUtil().screenWidth,
                                  height: ScreenUtil().screenHeight,
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      fit: BoxFit.cover,
                                      image: FileImage(
                                        state.image ?? File(''),
                                      ),
                                    ),
                                  ),
                                ),
                          BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              color: Colors.black.withOpacity(0.3),
                              width: ScreenUtil().screenWidth,
                              height: ScreenUtil().screenHeight,
                            ),
                          ),
                          Stack(
                            alignment: AlignmentDirectional.center,
                            children: [
                              ShowSVGA(
                                svgaAssetPath: AssetsManager.soundWaves,
                                width: 170,
                                height: 170,
                              ),
                              state.image == null
                                  ? ImageViewWidget(
                                      url: roomImage,
                                      boxFit: BoxFit.cover,
                                      width: 120,
                                      height: 120,
                                      radius: 60,
                                    )
                                  : Container(
                                      width: 120,
                                      height: 120,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        image: DecorationImage(
                                          fit: BoxFit.cover,
                                          image: FileImage(
                                            state.image ?? File(''),
                                          ),
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        ],
                      );
                    },
                  )
                : ValueListenableBuilder<Widget>(
                    valueListenable: ZegoController.localView,
                    builder: (context, value, child) {
                      if (value == Container()) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      } else {
                        return value;
                      }
                    },
                  ),
            LiveStreamTopSection(
              roomIntro: roomIntro,
              roomImage: roomImage,
            ),
            Positioned(
              bottom: 80.h,
              child: const ActionMenu(),
            ),
          ],
        );
      },
    );
  }
}
