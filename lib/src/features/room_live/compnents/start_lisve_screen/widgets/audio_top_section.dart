import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/domain/entities/my_data_entity.dart';
import 'package:general/src/features/home/data/model/my_rooms_model.dart';
import 'package:general/src/features/room/presentation/create_room/view/create_room_page.dart';
import 'package:general/src/features/room/room.dart';

class AudioTopSection extends StatefulWidget {
  final MyRoom? roomData;
  const AudioTopSection({super.key, required this.roomData});

  static late TextEditingController introController;
  static late TextEditingController nameController;

  @override
  State<AudioTopSection> createState() => _AudioTopSectionState();
}

class _AudioTopSectionState extends State<AudioTopSection> {
  @override
  void initState() {
    AudioTopSection.introController = TextEditingController(
      text: widget.roomData?.roomIntro ?? "",
    );

    AudioTopSection.nameController = TextEditingController(
      text: widget.roomData?.name ?? "",
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return widget.roomData?.id != 0
        ? roomData()
        : Container(
            width: ScreenUtil().screenWidth,
            height: 110.h,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: (0.3)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                PickImageBody(
                  image: widget.roomData?.cover ?? "",
                ),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: ScreenUtil().screenWidth * 0.55,
                      height: 35.h,
                      child: TextField(
                        controller: AudioTopSection.nameController,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: const InputDecoration(
                          hintText: "Enter Room Name",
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
                          contentPadding: EdgeInsets.symmetric(horizontal: 10),
                        ),
                      ),
                    ),
                    10.hBox,
                    SizedBox(
                      width: ScreenUtil().screenWidth * 0.55,
                      height: 35.h,
                      child: TextField(
                        controller: AudioTopSection.introController,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: const InputDecoration(
                          hintText: "Enter Room Intro",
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
                          contentPadding: EdgeInsets.symmetric(horizontal: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
  }

  Widget roomData() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OwnerOfRoom(
              roomName: widget.roomData?.name ?? "",
              roomData: EnterRoomModel(
                uuidOwnerRoom: widget.roomData?.ownerUuid,
              ),
              introRoom: widget.roomData?.roomIntro ?? "",
              roomImg: widget.roomData?.cover ?? "",
              imageColorEntity: ImageColorEntity(),
              specialIdImage: widget.roomData?.ownerSpecialId,
            ),
            Padding(
              padding: context.paddingOnly(top: 10),
              child: Row(
                children: [
                  InkWell(
                    child: Image.asset(
                      AssetsManager.shareRoom,
                      width: 20.w,
                      color: Colors.white,
                    ),
                    onTap: () async {},
                  ),
                  10.wBox,
                  InkWell(
                    child: Image.asset(
                      AssetsManager.exitRoomIcon,
                      width: 26.w,
                      height: 26.w,
                      color: ColorManager.white,
                    ),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
        10.hBox,
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              padding: context.paddingSymmetric(vertical: 4.0, horizontal: 8.0),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: (0.25)),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    AssetsManager.diamondsIcon,
                    scale: 3.8,
                  ),
                  3.wBox,
                  Text(
                    widget.roomData?.giftPrice ?? "",
                    style: context.bodyMedium
                        .size(12)
                        .colorExt(ColorManager.white),
                  ),
                ],
              ),
            ),
            const Spacer(),
            UserImage(
              key: ValueKey("cached_${MyDataModel.getInstance().id}}"),
              image: MyDataModel.getInstance().profile?.image ?? "",
              imageSize: 30.0.h,
            )
          ],
        ),
      ],
    );
  }
}
