import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/user_info_rank_widget.dart';
import 'package:general/src/features/games/domain/entities/ranking_entity.dart';

class RankContainerWidget extends StatelessWidget {
  final RankingEntity? usersRank;
  final bool isRankRoom;
  final bool? isCp;
  final bool? isSender;
  final bool? isWealth;
  final Color? bgColor;

  const RankContainerWidget({
    required this.usersRank,
    this.isRankRoom = false,
    super.key,
    this.bgColor,
    this.isSender,
    this.isWealth,
    this.isCp,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
              color: bgColor,
              border: Border.all(color: ColorManager.white),
              borderRadius: 25.radius),
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),

            padding: context.paddingOnly(bottom: 100.h, top: isRankRoom ? 20 : 0, start: 10, end: 10),
            itemBuilder: (context, index) {
              return UserInfoRankWidget(
                index: index + 4,
                userTopEntity: usersRank?.otherUsersEntity[index],
                isCp: isCp,
                isWealth:isWealth ,
                isSender: isSender,
              );
            },
            itemCount: usersRank?.otherUsersEntity.length ?? 0,
          ),
        ),
        if (isRankRoom == true) 20.hBox,
      ],
    );
  }
}
