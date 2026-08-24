import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/auth/presentation/splash/config_app/config_app_bloc.dart';
import 'package:general/src/features/home/data/model/my_rooms_model.dart';
import 'package:general/src/features/room_live/compnents/start_lisve_screen/widgets/audio_top_section.dart';

class AudioLiveScreen extends StatefulWidget {
  final MyRoom? roomData;
  const AudioLiveScreen({super.key, required this.roomData});

  static ValueNotifier<int> selectedInnerIndex = ValueNotifier<int>(0);

  @override
  State<AudioLiveScreen> createState() => _AudioLiveScreenState();
}

class _AudioLiveScreenState extends State<AudioLiveScreen> {
  @override
  initState() {
    super.initState();
    AudioLiveScreen.selectedInnerIndex.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          ImageViewWidget(
            url: widget.roomData?.roomBackground == null ||
                    widget.roomData?.roomBackground.isEmpty == true
                ? (di<ConfigAppBloc>().state.config?.roomBG ?? "")
                : (widget.roomData?.roomBackground ?? ""),
            boxFit: BoxFit.cover,
            width: ScreenUtil().screenWidth,
            height: ScreenUtil().screenHeight,
          ),
          SizedBox(
            width: ScreenUtil().screenWidth,
            height: ScreenUtil().screenHeight,
            child: Column(
              children: [
                SizedBox(
                  height: ScreenUtil().screenHeight * 0.08,
                ),
                Padding(
                  padding: context.paddingOnly(
                    start: 8.0,
                    end: 8.0,
                    bottom: 8.0,
                    top: ConstantsManager.isTempoApp ? 8 : 20,
                  ),
                  child: AudioTopSection(roomData: widget.roomData),
                ),
                40.hBox,
                if (widget.roomData?.id != 0)
                  ValueListenableBuilder<int>(
                    valueListenable: AudioLiveScreen.selectedInnerIndex,
                    builder: (context, selectedIndex, _) {
                      return ListView.builder(
                        itemCount: 3,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemBuilder: (context, rowIndex) {
                          int start = [1, 4, 4]
                              .sublist(0, rowIndex)
                              .fold(0, (sum, count) => sum + count);
                          return Padding(
                            padding: EdgeInsets.only(bottom: 5.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: List.generate(
                                [1, 4, 4][rowIndex] != 1 ? 4 : 1,
                                (itemIndex) {
                                  int globalIndex = start + itemIndex;
                                  return Expanded(
                                    flex: [1, 4, 4][rowIndex] == 1 ? 4 : 1,
                                    child: Padding(
                                      padding: context.paddingAll(7.5),
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 55.w,
                                            height: 55.h,
                                            padding: EdgeInsets.all(18.r),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: RadialGradient(
                                                colors: [
                                                  Colors.white.withOpacity(0.0),
                                                  Colors.white.withOpacity(0.5),
                                                ],
                                                center: Alignment.center,
                                                radius: 0.95,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.3),
                                                  blurRadius: 10,
                                                ),
                                              ],
                                            ),
                                            child: Center(
                                              child: Image.asset(
                                                AssetsManager.seat,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: 10.h,
                                          ),
                                          Text(
                                            "No.${globalIndex + 1}",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
