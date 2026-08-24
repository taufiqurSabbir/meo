part of 'package:general/src/features/agency/presentation/host_agency/view/component/agency_outer/agency_outer_screen.dart';

class _AdminsAndMembersBody extends StatelessWidget {
  const _AdminsAndMembersBody({required this.showAgencyModel});

  final ShowAgencyModel? showAgencyModel;

  @override
  Widget build(BuildContext context) {
    return const SizedBox();

    // return SingleChildScrollView(
    //   clipBehavior: Clip.none,
    //   scrollDirection: Axis.horizontal,
    //   child: Row(
    //     children: List.generate(
    //       (showAgencyModel!.members?.length ?? 0) + 1,
    //       (index) {
    //         // if (index == 0) {
    //           return InkWell(
    //             onTap: () {
    //               // Methods().userProfileNavigator(
    //               //   context: context,
    //               //   userId: showAgencyModel!.memberFamilyEntity?.id.toString(),
    //               // );
    //             },
    //             child: CardFamilyMemberWidget(
    //               image: showAgencyModel?.members?[index].profile?.image ?? '',
    //               frame: showAgencyModel?.members?[index].frame ?? '',
    //               name: showAgencyModel?.members?[index].name ?? '',
    //               type: StringManager.owner.tr(),
    //               amIOwner: true,
    //               amIAdmin: false,
    //             ),
    //           );
    //         // } else {
    //         //   return InkWell(
    //         //     onTap: () {
    //         //       Methods().userProfileNavigator(
    //         //         context: context,
    //         //         userId: showAgencyModel!.members![index - 1].id.toString(),
    //         //       );
    //         //     },
    //         //     child: CardFamilyMemberWidget(
    //         //       image: showAgencyModel!.members![index - 1].image,
    //         //       name: showAgencyModel!.members![index - 1].name,
    //         //       frame: showAgencyModel!.members![index - 1].frame,
    //         //       type: showAgencyModel!.members![index - 1].isFamilyAdmin
    //         //           ? StringManager.admin.tr()
    //         //           : StringManager.member.tr(),
    //         //       userId: showAgencyModel!.members![index - 1].id,
    //         //       ownerId: showAgencyModel!.memberFamilyEntity?.id ?? 0,
    //         //       isShowOptions: MyDataModel.getInstance().familyId ==
    //         //           showAgencyModel!.id,
    //         //       familyId: showAgencyModel!.id,
    //         //       familyStatus:
    //         //           showAgencyModel!.members![index - 1].familyStatus,
    //         //       amIOwner: false,
    //         //       amIAdmin:
    //         //           showAgencyModel!.members![index - 1].isFamilyAdmin,
    //         //     ),
    //         //   );
    //         // }
    //       },
    //     ),
    //   ),
    // );
  }
}
