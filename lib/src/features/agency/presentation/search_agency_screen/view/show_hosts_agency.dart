import 'package:general/src/core/widgets/id_with_copy.dart';
import 'package:general/src/features/agency/presentation/host_agency/view/component/agency_manager_screen/view/widgets/custom_row_widget.dart';

import '../../../../../../reels_viewer/reels_viewer.dart';
import '../../../../games/domain/entities/user_top_entity.dart';
import '../../../agency.dart';
import 'component/rank_container_widget.dart';
import 'component/top_three_widget.dart';

part 'component/agency_member.dart';

class ShowHostsAgency extends StatefulWidget {
  final AgenciesEntity? agencyData;
  final bool isProfile;

  const ShowHostsAgency({
    super.key,
    this.agencyData,
    required this.isProfile,
  });

  @override
  State<ShowHostsAgency> createState() => _ShowHostsAgencyState();
}

class _ShowHostsAgencyState extends State<ShowHostsAgency> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.white,
      appBar: const AppBarWidget(
        title: StringManager.agency1,
      ),
      body: BlocBuilder<ShowAgencyBloc, ShowAgencyState>(
        bloc: di<ShowAgencyBloc>(),
        builder: (context, state) {
          if (widget.isProfile && widget.agencyData == null) {
            return Stack(
              children: [
                HandlingDataWidget(
                  reqState: state.requestState,
                  title: StringManager.someThingWentWrong,
                  subTitle: StringManager.someThingWentWrong,
                  child: _buildAgencyUI(
                    ProfileParams(
                      img: state.data?.image ?? '',
                      agencyType: state.data?.agencyType ?? 'shipping',
                      name: state.data?.name ?? '',
                      id: state.data?.id?.toString() ?? '',
                      ownerImage: state.data?.owner?.profile?.image ?? '',
                      ownerName: state.data?.owner?.name ?? '',
                      owneruuid: state.data?.owner?.uuid?.toString() ?? '',
                      ownerId: state.data?.owner?.id ?? 0,
                      members: state.data?.members ?? [],
                      admins: state.data?.admins ?? [],
                      stars: state.data?.stars ?? [],
                    ),
                  ),
                ),
                if (!(StringManager.userType[1]! ||
                    StringManager.userType[2]! ||
                    StringManager.userType[6]!))
                  Positioned(
                    bottom: 10.h,
                    left: 0,
                    right: 0,
                    child: _buildJoinButton(
                      ProfileParams(
                        img: state.data?.image ?? '',
                        agencyType: state.data?.agencyType ?? 'shipping',
                        name: state.data?.name ?? '',
                        id: state.data?.id?.toString() ?? '',
                        ownerImage: state.data?.owner?.profile?.image ?? '',
                        ownerName: state.data?.owner?.name ?? '',
                        owneruuid: state.data?.owner?.uuid?.toString() ?? '',
                        ownerId: state.data?.owner?.id ?? 0,
                        members: state.data?.members ?? [],
                        admins: state.data?.admins ?? [],
                        stars: state.data?.stars ?? [],
                      ),
                    ),
                  ),
              ],
            );
          }

          return Stack(
            children: [
              _buildAgencyUI(
                ProfileParams(
                  img: widget.agencyData?.image ?? '',
                  agencyType: widget.agencyData?.agencyType ?? 'shipping',
                  name: widget.agencyData?.name ?? '',
                  id: widget.agencyData?.id?.toString() ?? '',
                  ownerImage: widget.agencyData?.owner?.image ?? '',
                  ownerName: widget.agencyData?.owner?.name ?? '',
                  owneruuid: widget.agencyData?.owner?.uuid?.toString() ?? '',
                  ownerId: widget.agencyData?.owner?.id ?? 0,
                  members: widget.agencyData?.members ?? [],
                  admins: widget.agencyData?.admins ?? [],
                  stars: widget.agencyData?.stars ?? [],
                ),
              ),
              if (!(StringManager.userType[1]! ||
                  StringManager.userType[2]! ||
                  StringManager.userType[6]!))
                Positioned(
                  bottom: 10.h,
                  left: 0,
                  right: 0,
                  child: _buildJoinButton(
                    ProfileParams(
                      img: widget.agencyData?.image ?? '',
                      agencyType: widget.agencyData?.agencyType ?? 'shipping',
                      name: widget.agencyData?.name ?? '',
                      id: widget.agencyData?.id?.toString() ?? '',
                      ownerImage: widget.agencyData?.owner?.image ?? '',
                      ownerName: widget.agencyData?.owner?.name ?? '',
                      owneruuid:
                          widget.agencyData?.owner?.uuid?.toString() ?? '',
                      ownerId: widget.agencyData?.owner?.id ?? 0,
                      members: widget.agencyData?.members ?? [],
                      admins: widget.agencyData?.admins ?? [],
                      stars: widget.agencyData?.stars ?? [],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  UserTopEntity memberEntityToUserTopEntity(MemberEntity member) {
    return UserTopEntity(
      userId: int.parse(member.uuid ?? '0'),
      name: member.name,
      avatar: member.image,
    );
  }

  List<UserTopEntity> convertMemberListToUserTopList(
      List<MemberEntity> members) {
    return members.map(memberEntityToUserTopEntity).toList();
  }

  Widget _buildAgencyUI(ProfileParams param) {
    return Padding(
      padding: context.paddingSymmetric(horizontal: 10),
      child: ListView(
        children: [
          Row(
            children: [
              UserImage(
                image: param.img,
                borderRadius: 50.radius,
                imageSize: 65.w,
              ),
              15.wBox,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: ScreenUtil().screenWidth * 0.7,
                    child: TextWidget(
                      param.name,
                      style: context.bodyMedium.w600.size(14),
                    ),
                  ),
                  IdWithCopyIcon(
                    userId: param.id.toString(),
                    idStyle: context.bodyMedium.w500.size(10),
                    mainAxisAlignment: MainAxisAlignment.start,
                  ),
                ],
              ),
            ],
          ),
          15.hBox,
          Row(
            children: [
              Text(
                StringManager.hostCenter.tr().toUpperCase(),
                style: context.bodyMedium
                    .size(12)
                    .colorExt(ColorManager.blackColor)
                    .w600,
              ),
              // Padding(
              //   padding: const EdgeInsets.symmetric(horizontal: 6),
              //   child: Stack(
              //     alignment: Alignment.topRight,
              //     children: [
              //       Center(
              //         child: Container(
              //           padding: const EdgeInsets.all(10),
              //           child: Text(
              //             StringManager.compitations.tr().toUpperCase(),
              //             style: context.bodyMedium.size(14).w700.colorExt(
              //                 ColorManager.blackColor.withValues(alpha: 0.5)),
              //           ),
              //         ),
              //       ),
              //       Positioned(
              //         top: 0,
              //         right: 0,
              //         child: Container(
              //           padding: const EdgeInsets.symmetric(
              //               horizontal: 6, vertical: 2),
              //           decoration: BoxDecoration(
              //             color: Colors.red,
              //             borderRadius: BorderRadius.circular(8),
              //           ),
              //           child: Text(
              //             StringManager.comingSoon.tr(),
              //             style: context.bodySmall
              //                 .colorExt(ColorManager.white)
              //                 .copyWith(fontSize: 10),
              //           ),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
            ],
          ),
          10.hBox,
          CustomRowWidget(
            title: StringManager.officeAdmin.tr(),
            iconName: AssetsManager.identitySetting2,
            scale: 2,
            color: ColorManager.primary,
            onTap: () {
              Methods().userProfileNavigator(
                context: context,
                userId: param.ownerId.toString(),
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                UserImage(
                  image: param.ownerImage,
                  borderRadius: 50.radius,
                  imageSize: 30.w,
                ),
                5.wBox,
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ScreenUtil().screenWidth * 0.4,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      param.ownerName,
                      style: context.bodyLarge.w400.size(14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
          10.hBox,
          CustomRowWidget(
            title: StringManager.agencyAdmins.tr(),
            iconName: AssetsManager.adminIcon,
            scale: 3,
            onTap: () => Navigator.pushNamed(context, Routes.adminsScreen,
                arguments: param.id),
            child: Row(
              children: List.generate(
                param.admins?.length ?? 0,
                (index) => Padding(
                  padding: context.paddingSymmetric(horizontal: 4),
                  child: UserImage(
                    image: param.admins?[index].image ?? '',
                    borderRadius: 50.radius,
                    imageSize: 30.w,
                  ),
                ),
              ),
            ),
          ),
          10.hBox,
          CustomRowWidget(
            title: StringManager.agencyStars.tr(),
            iconName: AssetsManager.agencyStar,
            scale: 15,
            onTap: () => Navigator.pushNamed(context, Routes.starsScreen,
                arguments: param.id),
            isNeedArrow: false,
            child: const SizedBox(),
          ),
          10.hBox,
          TopThreeWidgetAgency(
            usersEntity: param.stars ?? [],
            imageRank: '',
            isNeedSmallIcon: false,
            onTapImage: () {},
            nameColor: Colors.black,
          ),
          RankContainerWidgetAgency(
            usersRank: (param.stars?.length ?? 0) > 3
                ? List.of((param.stars ?? []).skip(3))
                : [],
          ),

          30.hBox,
          //const Spacer(),

          //const Spacer(),
        ],
      ),
    );
  }

// Widget _buildAgencyUI(ProfileParams param) {
//   return Stack(
//     children: [
//       NestedScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         headerSliverBuilder: (context, innerBoxIsScrolled) => [
//           SliverAppBar(
//             pinned: true,
//             expandedHeight: ScreenUtil().screenHeight * 0.42,
//             automaticallyImplyLeading: false,
//             systemOverlayStyle: SystemUiOverlayStyle.dark,
//             backgroundColor: ColorManager.white,
//             title: AnimatedSwitcher(
//               duration: const Duration(milliseconds: 100),
//               child: TextWidget(
//                 innerBoxIsScrolled ? param.name : '',
//                 style: context.bodyLarge.w600,
//               ),
//             ),
//             leading: IconButton(
//               onPressed: () => Navigator.pop(context),
//               style: TextButton.styleFrom(
//                 padding: EdgeInsets.zero,
//                 backgroundColor: ColorManager.transparent,
//               ),
//               icon: AnimatedSwitcher(
//                 duration: const Duration(milliseconds: 100),
//                 child: Icon(
//                   Icons.arrow_back,
//                   size: 18.5.h,
//                   color:
//                       innerBoxIsScrolled ? Colors.black : ColorManager.white,
//                 ),
//               ),
//             ),
//             centerTitle: true,
//             flexibleSpace: FlexibleSpaceBar(
//               background: Stack(
//                 clipBehavior: Clip.none,
//                 children: [
//                   ImageViewWidget(
//                     url: param.img,
//                     width: ScreenUtil().screenWidth,
//                     height: ScreenUtil().screenHeight * 0.32,
//                     boxFit: BoxFit.cover,
//                   ),
//                   Positioned(
//                     bottom: 0,
//                     child: Padding(
//                       padding: context.paddingSymmetric(horizontal: 20),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           ImageViewWidget(
//                             url: param.img,
//                             height: 120.w,
//                             width: 120.w,
//                             radius: 150.r,
//                           ),
//                           5.hBox,
//                           Padding(
//                             padding: context.paddingSymmetric(horizontal: 10),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 TextWidget(
//                                   param.name,
//                                   style: context.bodyMedium.w600
//                                       .colorExt(ColorManager.blackColor)
//                                       .size(15),
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 7.hBox,
//                                 Row(
//                                   children: [
//                                     TextWidget(
//                                       "ID: ${param.id}",
//                                       style: TextStyle(
//                                         color: ColorManager.blackColor
//                                             .withOpacity(0.4),
//                                         fontSize: 12.sp,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                     ),
//                                     3.wBox,
//                                     ImageWidget(
//                                       height: 12.h,
//                                       width: 12.w,
//                                       image: AssetsManager.copyFamily1,
//                                       color: ColorManager.grey2,
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                           10.hBox,
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//         body: _buildAgencyDetails(param),
//       ),
//       _buildJoinButton(param),
//     ],
//   );
// }
//
// Widget _buildAgencyDetails(ProfileParams param) {
//   return ListView(
//     padding: EdgeInsets.zero,
//     physics: const AlwaysScrollableScrollPhysics(),
//     children: [
//       _divider(),
//       20.hBox,
//       _sectionHeader(StringManager.agencyOwner),
//       10.hBox,
//       _ownerDetails(param),
//       10.hBox,
//       _divider(),
//       20.hBox,
//       _sectionHeader(StringManager.agencyMembers),
//       10.hBox,
//       Padding(
//         padding: context.paddingSymmetric(horizontal: 25),
//         child: AgencyMember(members: param.members),
//       ),
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//       20.hBox,
//     ],
//   );
// }
//
// Widget _divider() => Divider(
//       color: Colors.black.withOpacity(0.05),
//       thickness: 5,
//       height: 5,
//     );
//
// Widget _sectionHeader(String title) {
//   return Padding(
//     padding: context.paddingSymmetric(horizontal: 25),
//     child: TextWidget(
//       title,
//       style: TextStyle(
//         fontWeight: FontWeight.w600,
//         fontSize: 13.sp,
//       ),
//     ),
//   );
// }
//
// Widget _ownerDetails(ProfileParams param) {
//   return Padding(
//     padding: context.paddingSymmetric(horizontal: 25),
//     child: Row(
//       children: [
//         UserImage(
//           image: EndPoints.getImage(param.ownerImage),
//           imageSize: 40.w,
//         ),
//         10.wBox,
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             TextWidget(
//               param.ownerName,
//               style:
//                   context.bodyMedium.w600.colorExt(ColorManager.blackColor),
//               overflow: TextOverflow.ellipsis,
//             ),
//             7.hBox,
//             Row(
//               children: [
//                 TextWidget(
//                   "ID: ${param.ownerId}",
//                   style: TextStyle(
//                     color: ColorManager.blackColor.withOpacity(0.7),
//                     fontSize: 10.sp,
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//                 3.wBox,
//                 ImageWidget(
//                   height: 13.h,
//                   width: 13.w,
//                   image: AssetsManager.copyFamily1,
//                   color: ColorManager.grey2,
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ],
//     ),
//   );
// }
//

  Widget _buildJoinButton(ProfileParams param) {
    return BlocBuilder<JoinToAgenciesBloc, JoinToAgencyState>(
      bloc: di<JoinToAgenciesBloc>(),
      builder: (context, state) {
        return ButtonWidget(
          height: 40.h,
          width: ScreenUtil().screenWidth * 0.7,
          padding: const EdgeInsets.symmetric(horizontal: 30),
          isLoading: state.state.isLoading,
          onPressed: () {
            if (!state.state.isLoading) {
              di<JoinToAgenciesBloc>().add(
                JoinToAgencyEvent(agencyId: param.id, context: context),
              );
            }
          },
          title: StringManager.join.tr(),
        );
      },
    );
  }
}

class ProfileParams {
  final String img;
  final String name;
  final String id;
  final String ownerImage;
  final String ownerName;
  final String owneruuid;
  final int ownerId;
  final String agencyType;
  final List<MemberEntity> members;
  final List<StarEntity>? stars;
  final List<StarEntity>? admins;

  const ProfileParams({
    required this.img,
    required this.name,
    required this.id,
    required this.ownerImage,
    required this.ownerName,
    required this.owneruuid,
    required this.ownerId,
    required this.members,
    required this.agencyType,
    required this.stars,
    required this.admins,
  });
}
