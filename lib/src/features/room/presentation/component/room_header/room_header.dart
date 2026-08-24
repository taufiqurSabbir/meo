import 'package:share_plus/share_plus.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/services/dynamic_link_handler.dart';
import 'package:general/src/features/room/presentation/component/room_header/exit_room/exit_dialog.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/vip/vip.dart';
import 'package:general/src/features/auth/domain/entities/my_data_entity.dart';

class RoomHeader extends StatelessWidget {
  final EnterRoomModel room;
  final MyDataModel myDataModel;
  final String introRoom;
  final String roomName;
  final String roomImg;
  final String roomType;
  final String? specialIdImage;
  final ImageColorEntity? imageColorEntity;
  static bool isShareDialogOpen = false;

  const RoomHeader({
    required this.roomName,
    required this.introRoom,
    required this.roomImg,
    required this.room,
    required this.myDataModel,
    super.key,
    required this.roomType,
    this.specialIdImage,
    this.imageColorEntity,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.paddingOnly(
        start: 8.0,
        end: 8.0,
        bottom: 8.0,
        top: ConstantsManager.isTempoApp ? 8.0 : 30,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  if (HomePage.isConnectToInternet == true) {
                    context.pushNamedRoute(
                      Routes.settingScreenRoom,
                      arguments: room,
                    );
                  } else {
                    Methods.showToast(
                      context,
                      message: StringManager.pleaseCheckInternet.tr(),
                      isError: true,
                    );
                  }
                },
                child: OwnerOfRoom(
                  roomName: roomName,
                  roomData: room,
                  introRoom: introRoom,
                  roomImg: roomImg,
                  imageColorEntity: imageColorEntity,
                  specialIdImage: specialIdImage,
                ),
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
                      onTap: () async {
                        RoomHeader.isShareDialogOpen = true;
                        String link =
                            await DynamicLinkHandler.instance.createDynamicLink(
                          room.id.toString(),
                          'room',
                        );
                        Share.share(link);
                      },
                    ),
                    10.wBox,
                    InkWell(
                      child: Image.asset(
                        AssetsManager.exitRoomIcon,
                        width: 26.w,
                        height: 26.w,
                        color: ColorManager.white,
                      ),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => Dialog(
                            backgroundColor: ColorManager.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            insetPadding:
                                const EdgeInsets.symmetric(horizontal: 30),
                            child: ExitWidget(
                              roomData: room,
                              myDataModel: myDataModel,
                            ),
                          ),
                        );
                      },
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
              RankWidget(roomEntity: room),
              const Spacer(),
              StreamBuilder<List<ZegoUIKitUser>>(
                stream: ZegoUIKit.instance
                    .getUserListStream()
                    .distinct((prev, next) => equalsUserLists(prev, next)),
                initialData: ZegoUIKit.instance.getAllUsers(),
                builder: (context, snapshot) {
                  final users = snapshot.data ?? const [];

                  return NumberOfVisitor(
                    ownerId: '${RoomData.instance.room.ownerId}',
                    vistors: users,
                    myDataModel: myDataModel,
                    roomData: RoomData.instance.room,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

}

bool equalsUserLists(
    List<ZegoUIKitUser> prev,
    List<ZegoUIKitUser> next,
    ) {
  if (prev.length != next.length) return false;
  for (int i = 0; i < prev.length; i++) {
    if (prev[i].id != next[i].id) return false;
  }
  return true;
}