part of '../family_rank_page.dart';

class TopThreeFamiliesBody extends StatelessWidget {
  final List<FamilyRankEntity> families;

  const TopThreeFamiliesBody({required this.families, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 420.h,
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          Positioned(
            top: 5.h,
            child: TopUserItem(
              familyRankEntity: families.isNotEmpty ? families[0] : null,
              frameImage: AssetsManager.charmRank1Frame,
              isUpper: true,
              // isFamily: false,
              // isRoom: true,
              // isRoomRank: isRoomank,
              // isCharm: isCharm,
              // isCp: isCp,
              // isWealth: isWealth,
            ),
          ),
          Positioned(
            bottom: 0.h,
            child: SizedBox(
              width: ScreenUtil().screenWidth,
              child: Stack(
                alignment: AlignmentDirectional.center,
                children: [
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: TopUserItem(
                      familyRankEntity:
                          families.length == 2 ? families[1] : null,
                      frameImage: AssetsManager.charmRank2Frame,
                      // isFamily: true,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: TopUserItem(
                      familyRankEntity:
                          families.length == 3 ? families[2] : null,
                      frameImage: AssetsManager.charmRank3Frame,
                      // isFamily: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    // return Padding(
    //   padding: context.paddingSymmetric(horizontal: 20),
    //   child: Stack(
    //     alignment: Alignment.center,
    //     children: [
    //       Positioned(
    //         top: 100.h,
    //         child: Image.asset(
    //           AssetsManager.rankBase,
    //           height: ScreenUtil().screenWidth * 0.380,
    //           width: ScreenUtil().screenWidth,
    //           fit: BoxFit.fill,
    //         ),
    //       ),
    //       Row(
    //         mainAxisAlignment: MainAxisAlignment.center,
    //         children: [
    //           TopUserItem(
    //             familyRankEntity: families.length >= 3 ? families[2] : null,
    //             backgroundImage: AssetsManager.rankFrame2,
    //             // isUpper: false,
    //           ),
    //           TopUserItem(
    //             familyRankEntity: families.isNotEmpty ? families[0] : null,
    //             backgroundImage: AssetsManager.rankFrame1,
    //             isUpper: true,
    //             imageSize: 55.w,
    //           ),
    //           TopUserItem(
    //             familyRankEntity: families.length >= 2 ? families[1] : null,
    //             backgroundImage: AssetsManager.rankFrame3,
    //             // isUpper: false,
    //           ),
    //         ],
    //       ),
    //     ],
    //   ),
    // );
  }
}
