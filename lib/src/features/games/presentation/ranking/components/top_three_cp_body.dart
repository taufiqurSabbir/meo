/*
import 'package:general/src/core/index.dart';
import 'package:general/src/features/games/domain/entities/cp_entity.dart';
import 'package:general/src/features/games/games.dart';
import 'package:general/src/features/games/presentation/ranking/widgets/top_three_item_cp.dart';

class TopThreeBodyCp extends StatelessWidget {
  final List<CpUserRankEntity> usersEntity;
  final String imageRank;
  final int indexTap;

  const TopThreeBodyCp({
    super.key,
    this.usersEntity = const [],
    required this.imageRank,
    required this.indexTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        2.wBox,
        TopThreeItemCp(
          userTopEntity: usersEntity.length >= 2 ? usersEntity[1] : null,
          indexTap:indexTap,
          frameImage: AssetsManager.frameTowRank,
        ),
        TopThreeItemCp(
          userTopEntity: usersEntity.isNotEmpty ? usersEntity[0] : null,
          indexTap:indexTap,
          frameImage: AssetsManager.frameOneRank,
          isUpper: true,
        ),
        TopThreeItemCp(
          userTopEntity: usersEntity.length > 2 ? usersEntity[2] : null,
          indexTap:indexTap,
          frameImage: AssetsManager.frameThreeRank,
        ),
        2.wBox,
      ],
    );
  }
}
*/
