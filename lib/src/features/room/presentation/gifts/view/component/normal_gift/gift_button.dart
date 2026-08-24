import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/core/widgets/show_svga.dart';
import 'package:general/src/features/room/data/model/enter_room_model.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/zego/zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

class GiftButton extends StatelessWidget {
  const GiftButton(
      {required this.myDataModel,
      required this.users,
      required this.roomData,
      super.key});

  final MyDataModel myDataModel;
  final List<ZegoUIKitUser> users;
  final EnterRoomModel? roomData;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        bottomDailog(
          context: context,
          barrierColor: ColorManager.transparent,
          widget: GiftScreen(
            users: users,
            roomData: roomData!,
            myDataModel: myDataModel,
            isSingleUser: false,
            isRoom: true,
            userId: null,
            userImage: null,
            userName: null,
          ),
        );
      },
      child: ShowSVGA(
        svgaAssetPath: AssetsManager.giftRoom,
        width: 35.w,
        height: 35.h,
      ),
    );
  }
}
