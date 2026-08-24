import 'package:flutter/cupertino.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/room/data/model/enter_room_model.dart';
import 'package:general/src/features/room/data/model/user_in_room_model.dart';
import 'package:general/src/features/room/presentation/component/room_header/number_of_visitor/visitors_room_screen/visitors_room_screen.dart';
import 'package:general/src/features/room/presentation/room_controller.dart';
import 'package:general/zego/zego_uikit/src/services/defines/user.dart';

class VisitorAvatar extends StatelessWidget {
  final String image;
  final String userId;
  final double size;

  const VisitorAvatar({
    super.key,
    required this.image,
    required this.userId,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return UserImage(
      key: ValueKey("cached_$userId}"),
      image: image,
      imageSize: size,
    );
  }
}

class NumberOfSingleLiveVisitor extends StatelessWidget {
  final MyDataModel myDataModel;
  final String ownerId;
  final List<int> vistors;
  final EnterRoomModel roomData;

  const NumberOfSingleLiveVisitor({
    required this.ownerId,
    required this.vistors,
    required this.myDataModel,
    required this.roomData,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final int visitorsCount = vistors.length;

    if (visitorsCount == 0) return const SizedBox();

    final visitorWidgets = List.generate(
      visitorsCount,
      (index) {
        return Padding(
          padding: context.paddingSymmetric(horizontal: 3.0),
          child: UsersCache().getUser(vistors[index]) != null
              ? VisitorAvatar(
                  image: UsersCache().getUser(vistors[index])?.image ?? "",
                  userId: vistors[index].toString(),
                  size: 30.0.h,
                )
              : FutureBuilder<Map<int, UserInRoomModel>>(
                  future: getUsersByIds([vistors[index]]),
                  builder: (context, snapshot) {
                    final fetchedUser = snapshot.data?[vistors[index]] ??
                        const UserInRoomModel();
                    return VisitorAvatar(
                      image: fetchedUser.image ?? "",
                      userId: vistors[index].toString(),
                      size: 30.0.h,
                    );
                  },
                ),
        );
      },
    );

    return SizedBox(
      height: 30.h,
      width: visitorsCount <= 3
          ? (visitorsCount * 45.w + 50.w)
          : ScreenUtil().screenWidth * 0.48,
      child: InkWell(
        onTap: () {
          bottomDailog(
            context: context,
            widget: VisitorsRoomScreen(
              roomData: roomData,
              vistors: vistors
                  .map((id) => ZegoUIKitUser(id: id.toString(), name: ""))
                  .toList(),
            ),
          );
        },
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          children: [
            Container(
              margin: context.paddingSymmetric(vertical: 5),
              padding: context.paddingSymmetric(horizontal: 5, vertical: 2),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
              child: Center(
                child: Text(
                  visitorWidgets.length.toString(),
                  style: context.bodySmall.size(10),
                ),
              ),
            ),
            5.wBox,
            Container(
              padding: context.paddingAll(5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.25),
                borderRadius: const BorderRadius.all(Radius.circular(25)),
              ),
              child: Icon(
                CupertinoIcons.person,
                size: 18.w,
                color: Colors.white,
              ),
            ),
            5.wBox,
            ...visitorWidgets,
          ],
        ),
      ),
    );
  }
}
