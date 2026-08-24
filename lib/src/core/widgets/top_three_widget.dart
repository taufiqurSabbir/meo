import 'package:general/src/core/index.dart';
import 'package:general/src/features/games/domain/entities/user_top_entity.dart';
import 'package:general/src/features/room/presentation/component/room_header/rank_room/view/rank_room_page.dart';

class TopThreeWidget extends StatelessWidget {
  final List<UserTopEntity> usersEntity;
  final String imageRank;
  final bool? isRoom;
  final bool? isCharm;
  final bool? isWealth;
  final bool? isRoomank;
  final bool? isCp;

  const TopThreeWidget({
    super.key,
    this.usersEntity = const [],
    required this.imageRank,
    this.isRoom,
    this.isCharm,
    this.isWealth,
    this.isRoomank,
    this.isCp,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            LeaderboardCardWidget(
              userTopEntity: usersEntity.length > 2 ? usersEntity[1] : null,
              frameImage: AssetsManager.frameOneRank,
              isFamily: false,
              isRoom: true,
              isRoomRank: isRoomank,
              isCharm: isCharm,
              isCp: isCp,
              isWealth: isWealth,
            ),
            LeaderboardCardWidget(
              userTopEntity: usersEntity.isNotEmpty ? usersEntity[0] : null,
              frameImage: AssetsManager.frameTowRank,
              isUpper: true,
              isFamily: false,
              isRoom: true,
              isRoomRank: isRoomank,
              isCharm: isCharm,
              isCp: isCp,
              isWealth: isWealth,
            ),
            LeaderboardCardWidget(
              userTopEntity: usersEntity.length > 2 ? usersEntity[2] : null,
              frameImage: AssetsManager.frameThreeRank,
              isFamily: false,
              isRoom: true,
              isRoomRank: isRoomank,
              isCharm: isCharm,
              isCp: isCp,
              isWealth: isWealth,
            ),
          ],
        ),
      ],
    );
  }
}
