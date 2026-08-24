import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/id_with_copy.dart';
import 'package:general/src/features/auth/domain/entities/my_data_entity.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

class OwnerOfRoom extends StatelessWidget {
  final EnterRoomModel roomData;
  final String introRoom;
  final String roomImg;
  final String roomName;
  final String? specialIdImage;
  final ImageColorEntity? imageColorEntity;

  const OwnerOfRoom({
    required this.roomName,
    required this.roomData,
    required this.introRoom,
    required this.roomImg,
    required this.specialIdImage,
    required this.imageColorEntity,
    super.key,
  });
  static ValueNotifier<int> isEditRoom = ValueNotifier<int>(0);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160.w,
      height: 50.h,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: (0.25)),
        borderRadius: BorderRadius.only(
          topLeft: 25.radiusCircular,
          bottomLeft: 25.radiusCircular,
          topRight: 25.radiusCircular,
          bottomRight: 25.radiusCircular,
        ),
      ),
      padding: EdgeInsets.only(
        right: 15.w,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(3),
            child: Stack(
              alignment: AlignmentDirectional.bottomEnd,
              children: [
                Container(
                  key: MainController.streamType.value == "audio"
                      ? null
                      : RoomScreenState.seatAvatarKeys[
                          RoomData.instance.room.ownerId.toString()],
                  decoration: BoxDecoration(
                    border: Border.all(color: ColorManager.white, width: 0.4),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: ImageViewWidget(
                    url: roomImg == ''
                        ? EndPoints.getImage(roomData.roomCover ?? "")
                        : EndPoints.getImage(roomImg),
                    height: 40.h,
                    width: 40.w,
                    radius: 21.r,
                  ),
                ),
                if (roomData.vip != null && roomData.vip?.oldImage != '')
                  roomData.vip?.oldImage?.contains('.svg') == true
                      ? CacheSvgaWidget(
                          url: roomData.vip?.oldImage ?? '',
                          height: 20.h,
                          width: 20.w,
                          shape: BoxShape.circle,
                        )
                      : ImageViewWidget(
                          url: roomData.vip?.oldImage ?? '',
                          height: 20.h,
                          width: 20.w,
                          shape: BoxShape.circle,
                          boxFit: BoxFit.fill,
                        ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(5.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 85.w,
                    minWidth: 10.w,
                  ),
                  child: TextScroll(
                    roomName == "" ? roomData.roomName ?? "" : roomName,
                    velocity: const Velocity(pixelsPerSecond: Offset(50, 0)),
                    pauseBetween: const Duration(milliseconds: 1000),
                    style: context.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: roomData.vip?.colorName != null &&
                                (roomData.vip?.colorName ?? '').isNotEmpty
                            ? Color(
                                int.parse(
                                  (roomData.vip?.colorName ?? '')
                                      .replaceFirst('#', '0xff'),
                                ),
                              )
                            : ColorManager.white),
                    textDirection: TextDirection.ltr,
                  ),
                ),
                IdWithCopyIcon(
                  needCopyIcon: true,
                  isSpecial: (roomData.ownerSpecialId != null &&
                          roomData.ownerSpecialId?.isNotEmpty == true)
                      ? true
                      : (specialIdImage?.isNotEmpty ?? false),
                  specialImg: roomData.ownerSpecialId?.isNotEmpty == true
                      ? (roomData.ownerSpecialId ?? "")
                      : (specialIdImage ?? ''),
                  color: roomData.ownerImageColor?.color?.isNotEmpty == true
                      ? (roomData.ownerImageColor?.color ?? "")
                      : imageColorEntity?.color,
                  img: roomData.ownerImageColor?.image?.isNotEmpty == true
                      ? (roomData.ownerImageColor?.image ?? "")
                      : imageColorEntity?.image,
                  idStyle: context.bodyMedium.w400
                      .colorExt(
                        (roomData.ownerImageColor?.color?.isNotEmpty == true
                            ? Color(int.parse(
                                '${roomData.ownerImageColor?.color?.replaceAll('#', '0xff')}'))
                            : imageColorEntity?.color?.isNotEmpty == true
                                ? Color(int.parse(
                                    '${imageColorEntity?.color?.replaceAll('#', '0xff')}'))
                                : ColorManager.white),
                      )
                      .copyWith(height: 0.1, fontSize: 11.sp),
                  userId: roomData.uuidOwnerRoom ?? '',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
