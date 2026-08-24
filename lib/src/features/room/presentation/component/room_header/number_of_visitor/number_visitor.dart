import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/room/room.dart';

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

class NumberOfVisitor extends StatelessWidget {
  final MyDataModel myDataModel;
  final String ownerId;
  final List<ZegoUIKitUser> vistors;
  final EnterRoomModel roomData;

  const NumberOfVisitor({
    required this.ownerId,
    required this.vistors,
    required this.myDataModel,
    required this.roomData,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final visitorsCount = vistors.length;

    final displayCount = visitorsCount == 6
        ? 6
        : visitorsCount > 6
            ? 5
            : visitorsCount;

    final visitorWidgets = List.generate(
      displayCount,
      (index) {
        return Padding(
          padding: context.paddingSymmetric(horizontal: 3.0),
          child: ValueListenableBuilder<Map<String, String>>(
            valueListenable: vistors[index].inRoomAttributes,
            builder: (context, value, child) {
              return VisitorAvatar(
                image: value['avatar'] ??
                    UsersCache().getUser(int.parse(vistors[index].id))?.image ??
                    "",
                userId: vistors[index].id,
                size: visitorsCount == 6 ? 29.0.h : 30.0.h,
              );
            },
          ),
        );
      },
    );

    return InkWell(
      onTap: () {
        bottomDailog(
          context: context,
          widget: VisitorsRoomScreen(
            roomData: roomData,
            vistors: vistors,
          ),
        );
      },
      child: Row(
        children: [
          if (visitorsCount > 7)
            Container(
              padding: context.paddingSymmetric(vertical: 5.0, horizontal: 6.0),
              decoration: BoxDecoration(
                color: ColorManager.primary,
                borderRadius: 40.radius,
              ),
              child: Text(
                '+${visitorsCount - 6}',
                style: context.bodySmall.colorExt(Colors.white).size(12),
              ),
            ),
          SizedBox(
            height: 27.5.h,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: visitorWidgets,
            ),
          ),
          if (visitorsCount <= 7)
            Text(
              visitorsCount.toString(),
              style: context.bodyLarge.colorExt(Colors.white),
            ),
        ],
      ),
    );
  }
}
