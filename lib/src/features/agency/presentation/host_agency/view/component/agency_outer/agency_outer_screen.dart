import 'package:general/src/core/index.dart';
import 'package:general/src/features/agency/data/model/show_agency_model.dart';

//part 'widgets/header_body.dart';
part 'widgets/admins_and_members_body.dart';

// class AgencyOuterScreen extends StatefulWidget {
//   final String agencyId;
//
//   const AgencyOuterScreen({super.key, required this.agencyId});
//
//   @override
//   State<AgencyOuterScreen> createState() => _AgencyOuterScreenState();
// }
//
// class _AgencyOuterScreenState extends State<AgencyOuterScreen> {
//   final ScrollController _scrollController = ScrollController();
//   bool _showTitle = false;
//   final ShowAgencyBloc _showFamilyBloc = di<ShowAgencyBloc>();
//
//
//   @override
//   void initState() {
//     _showFamilyBloc.add(ShowAgencyEvent(agencyId: widget.agencyId));
//
//
//     _scrollController.addListener(() {
//       if (_scrollController.offset > 200 && !_showTitle) {
//         setState(() {
//           _showTitle = true;
//         });
//       } else if (_scrollController.offset <= 200 && _showTitle) {
//         setState(() {
//           _showTitle = false;
//         });
//       }
//     });
//
//     super.initState();
//   }
//
//   @override
//   void dispose() {
//     _scrollController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: BlocBuilder<ShowAgencyBloc, ShowAgencyState>(
//         bloc: _showFamilyBloc,
//         builder: (context, state) {
//           return HandlingDataWidget(
//             reqState: state.requestState,
//             title: StringManager.someThingWentWrong.tr(),
//             subTitle: StringManager.noDataYet.tr(),
//             child: NestedScrollView(
//               physics: const AlwaysScrollableScrollPhysics(),
//               controller: _scrollController,
//               headerSliverBuilder: (context, innerBoxIsScrolled) => [
//                 SliverAppBar(
//                   pinned: true,
//                   expandedHeight: ScreenUtil().screenHeight * 0.35,
//                   automaticallyImplyLeading: false,
//                   systemOverlayStyle: SystemUiOverlayStyle.dark,
//                   backgroundColor: ColorManager.white,
//                   title: TextWidget(
//                     StringManager.agency.tr(),
//                     style: context.bodyLarge.w600.colorExt(
//                         (_showTitle == true)
//                             ? ColorManager.black
//                             : ColorManager.white),
//                   ),
//                   leading: IconButton.filled(
//                     onPressed: () => Navigator.pop(context),
//                     style: TextButton.styleFrom(
//                       padding: context.paddingZero(),
//                       backgroundColor: ColorManager.transparent,
//                       // shape: RoundedRectangleBorder(
//                       //   borderRadius: 4.radius,
//                       //   side: const BorderSide(
//                       //     color: Color(0xFFE8E9E9),
//                       //   ),
//                       // ),
//                     ),
//                     icon: Icon(
//                       Icons.arrow_back_ios,
//                       size: 18.5.h,
//                       color: ColorManager.black,
//                     ),
//                   ),
//                   centerTitle: true,
//                   // actions: [
//                   //   Row(
//                   //     children: [
//                   //       // if (state.showFamilyEntity != null &&
//                   //       //     (state.showFamilyEntity!.amIOwner! ||
//                   //       //         state.showFamilyEntity!.amIAdmin!))
//                   //       // InkWell(
//                   //       //   onTap: () => Navigator.pushNamed(
//                   //       //     context,
//                   //       //     Routes.familyRequests,
//                   //       //     arguments:
//                   //       //         state.showFamilyEntity!.id.toString(),
//                   //       //   ),
//                   //       //   child: Stack(
//                   //       //     alignment: AlignmentDirectional.center,
//                   //       //     children: [
//                   //       //       Icon(
//                   //       //         CupertinoIcons.bell_fill,
//                   //       //         color: (_showTitle == true)
//                   //       //             ? ColorManager.black
//                   //       //             : ColorManager.white,
//                   //       //         size: 20.h,
//                   //       //       ),
//                   //       //       if (state.showFamilyEntity!.numOfRequests !=0)
//                   //       //         Align(
//                   //       //           alignment:
//                   //       //               AlignmentDirectional.topEnd,
//                   //       //           child: Container(
//                   //       //             margin: context.paddingOnly(
//                   //       //                 bottom: 8, start: 7),
//                   //       //             padding: context.paddingAll(3),
//                   //       //             decoration: const BoxDecoration(
//                   //       //               color: ColorManager.redAccount,
//                   //       //               shape: BoxShape.circle,
//                   //       //             ),
//                   //       //             child: Center(
//                   //       //               child: TextWidget(
//                   //       //                 state.showFamilyEntity!
//                   //       //                     .numOfRequests
//                   //       //                     .toString(),
//                   //       //                 style: context.bodySmall
//                   //       //                     .colorExt(
//                   //       //                         ColorManager.black)
//                   //       //                     .size(9),
//                   //       //               ),
//                   //       //             ),
//                   //       //           ),
//                   //       //         )
//                   //       //     ],
//                   //       //   ),
//                   //       // ),
//                   //       4.wBox,
//                   //
//                   //       MoreIconBody(
//                   //         iconColor: (_showTitle == true)
//                   //             ? ColorManager.black
//                   //             : ColorManager.white,
//                   //         familyEntity: state.data,
//                   //         isNewRequest:  (state.showFamilyEntity!.numOfRequests !=0),
//                   //       ),
//                   //     ],
//                   //   ),
//                   // ],
//                   flexibleSpace: FlexibleSpaceBar(
//                     background: SizedBox(
//                       width: ScreenUtil().screenWidth,
//                       height: ScreenUtil().screenHeight * 0.43,
//                       child: ImageViewWidget(
//                         url: EndPoints.getImage(
//                             state.data?.image ?? ''),
//                         width: ScreenUtil().screenWidth,
//                         height: ScreenUtil().screenHeight * 0.43,
//                         boxFit: BoxFit.cover,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//               body: RefreshIndicatorWidget(
//                 onRefresh: () async {
//                   // _showFamilyBloc
//                   //     .add(ShowFamilyEvent(familyId: widget.familyId));
//                   // _familyRoomBloc.add(
//                   //     GetFamilyRoomEvent(familyId: widget.familyId));
//                 },
//                 child: ListView(
//                   padding: EdgeInsets.zero,
//                   children: [
//                     // _HeaderBody(
//                     //   familyEntity: state.data,
//                     //
//                     // ),
//                     Container(
//                       padding: context.paddingAll(15),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // IndicatorRowWidget(
//                           //   title:
//                           //   '${StringManager.familyMember.tr()} (${((state.showFamilyEntity?.members?.length ?? 0) + 1)}/${state.showFamilyEntity?.maxNumOfMembers})',
//                           //   onTap: () => Navigator.pushNamed(
//                           //     context,
//                           //     Routes.familyMembers,
//                           //     arguments: MemberFamilyParam(
//                           //       owner: state.showFamilyEntity!
//                           //           .memberFamilyEntity!,
//                           //       familyId: state.showFamilyEntity!.id!,
//                           //     ),
//                           //   ),
//                           // ),
//                           10.hBox,
//                           _AdminsAndMembersBody(
//                               showAgencyModel: state.data),
//                           35.hBox,
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//
//         },
//       ),
//
//     );
//   }
// }
