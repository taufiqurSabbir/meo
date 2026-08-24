/*
import 'package:general/src/core/index.dart';
import 'package:general/src/features/games/domain/entities/cp_entity.dart';
import 'package:general/src/features/games/presentation/ranking/widgets/user_info_rank_widget_cp.dart';


class RankContainerWidgetCp extends StatelessWidget {
  final CpEntity? usersRank;
  final int? indexTap;
  final bool? isSender;
  final Color? bgColor;

  const RankContainerWidgetCp({
    required this.usersRank,
    super.key,
    this.bgColor,
    this.isSender,
    this.indexTap,
  });

  @override
  Widget build(BuildContext context) {
    Methods.printLog('${usersRank?.firstThree?.length}llllllllll');
    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width,
          height: ScreenUtil().screenHeight * 0.70,
          // margin: context.paddingSymmetric( vertical: 10.0),
          decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: ColorManager.backgroundOtherUsersRank,
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25.r),
                topRight: Radius.circular(25.r),
              )),
          child: ListView.builder(
            shrinkWrap: true,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: context.paddingSymmetric(vertical: 5).copyWith(bottom: 80.h),
            itemBuilder: (context, index) {
              return UserInfoRankWidgetCp(
                index: index + 4,
                userTopEntity: usersRank!.others![index],
                indexTap: indexTap,
                isSender: isSender,
              );
            },
            itemCount:  usersRank?.others?.length??0,
          ),
        ),
      ],
    );
  }
}
*/
