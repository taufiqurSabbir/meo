import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room/presentation/create_room/view/create_room_page.dart';
import 'package:general/src/features/room/room.dart';

class LiveStreamTopSection extends StatefulWidget {
  final String roomIntro;
  final String roomImage;
  const LiveStreamTopSection({
    super.key,
    required this.roomIntro,
    required this.roomImage,
  });

  static late TextEditingController controller;

  @override
  State<LiveStreamTopSection> createState() => _LiveStreamTopSectionState();
}

class _LiveStreamTopSectionState extends State<LiveStreamTopSection> {
  @override
  void initState() {
    LiveStreamTopSection.controller = TextEditingController(
      text: widget.roomIntro,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.only(top: 70.h),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              width: ScreenUtil().screenWidth,
              height: 110.h,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: (0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PickImageBody(
                    image: widget.roomImage,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    children: [
                      SizedBox(
                        width: ScreenUtil().screenWidth * 0.55,
                        height: 30.h,
                        child: TextScroll(
                          MyDataModel.getInstance().name ?? '',
                          velocity:
                              const Velocity(pixelsPerSecond: Offset(50, 0)),
                          pauseBetween: const Duration(milliseconds: 1000),
                          style: context.bodyMedium
                              .size(16)
                              .colorExt(ColorManager.whiteColor)
                              .w400,
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                      SizedBox(
                        width: ScreenUtil().screenWidth * 0.55,
                        height: 35.h,
                        child: TextField(
                          controller: LiveStreamTopSection.controller,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: const InputDecoration(
                            hintText: "Enter Live Title",
                            hintStyle: TextStyle(color: Colors.white70),
                            fillColor: Colors.transparent,
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
