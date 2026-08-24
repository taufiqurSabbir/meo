import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/id_with_copy.dart';
import 'package:general/src/features/agency/agency.dart';
import 'package:general/src/features/agency/presentation/host_agency/view/component/agency_manager_screen/view/widgets/custom_row_widget.dart';
import 'package:general/src/features/profile/presentation/coins/bloc/my_store_bloc/my_store_bloc.dart';


part 'components/header_body.dart';

part 'components/withdrawal_body.dart';

part 'components/withdrawal_row_body.dart';

class AgencyMemberScreen extends StatefulWidget {
  final TabController controller;

  const AgencyMemberScreen({required this.controller, super.key});

  @override
  State<AgencyMemberScreen> createState() => _AgencyMemberScreenState();
}

class _AgencyMemberScreenState extends State<AgencyMemberScreen> {
  final _showAgencyBloc = di<ShowAgencyBloc>();

  final _reportBloc = di<AgencyHostReportBloc>();

  final MyStoreBloc _storeBloc = di<MyStoreBloc>();

  String selectedDate = "${DateTime.now().year}/${DateTime.now().month}";

  @override
  void initState() {
    _showAgencyBloc.add(const ShowAgencyEvent(isFirstLoading: true));

    _reportBloc.add(AgencyHostReportEvent(
      isFirsLoading: true,
      mounth: selectedDate.split('/')[1],
      year: selectedDate.split('/')[0],
    ));

    if (!_storeBloc.state.reqState.isLoaded) {
      _storeBloc.add(const GetMyStoreEvent());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox();
//     return Container(
//       color: ColorManager.offWhite,
//       child: BlocBuilder<ShowAgencyBloc, ShowAgencyState>(
//         bloc: _showAgencyBloc,
//         builder: (context, state) {
//           return HandlingDataWidget(
//             reqState: state.requestState,
//             title: StringManager.noAgencyDataNowTitle.tr(),
//             subTitle: StringManager.noAgencyDataNowSubTitle.tr(),
//             child: Container(
//               padding: context.paddingSymmetric(horizontal: 8),
//               height: ScreenUtil().screenHeight,
//               width: ScreenUtil().screenWidth,
//               child: RefreshIndicator(
//                 onRefresh: () async {
//                   _showAgencyBloc.add(const ShowAgencyEvent());
//                   _storeBloc.add(const GetMyStoreEvent());
//                   _reportBloc.add(
//                     AgencyHostReportEvent(
//                       mounth: selectedDate.split('/')[1],
//                       year: selectedDate.split('/')[0],
//                     ),
//                   );
//                 },
//                 child: CustomScrollView(
//                   slivers: [
//                     SliverToBoxAdapter(
//                         child: AppBarWidget(
//                           title: StringManager.agency.tr(),
//                         )),
//                     SliverToBoxAdapter(
//                       child: _HeaderBody(
//                         state: state,
//                       ),
//                     ),
//                     SliverToBoxAdapter(child: 10.hBox),
//                     SliverToBoxAdapter(
//                       child: Padding(
//                         padding: context.paddingSymmetric(horizontal: 15),
//                         child: DateWidget(
//                           isManager: false,
//                           selectedDate: (value) {
//                             selectedDate = value;
//                           },
//                         ),
//                       ),
//                     ),
//                     SliverToBoxAdapter(child: 5.hBox),
//                     // const SliverToBoxAdapter(
//                     //   child: _WithdrawalRowBody(),
//                     // ),
//                     SliverToBoxAdapter(
//                       child: _WithdrawalBody(
//                         bloc: _reportBloc,
//                       ),
//                     ),
//                     const SliverToBoxAdapter(child: BlocBuilder<SubjectBloc, SubjectState>(
//   builder: (context, state) {
//     return MonthlyData();
//   },
// )),
//                     SliverToBoxAdapter(child: 10.hBox),
//                     SliverToBoxAdapter(
//                       child:
//                       (_showAgencyBloc.state.data?.userAgencyStatus ?? 0) ==
//                           1
//                           ? Column(
//                         children: [
//                           TabBarAgency(
//                             isOwner: false,
//                             controller: widget.controller,
//                           ),
//                           SizedBox(
//                             width: ScreenUtil().screenWidth,
//                             height: ScreenUtil().screenHeight * 0.38,
//                             child: TabBarView(
//                               controller: widget.controller,
//                               children: const [
//                                 DailyData(
//                                   isAdmin: true,
//                                 ),
//                                 // TabBarViewApplication(),
//                                 TabBarViewRecord(),
//                               ],
//                             ),
//                           ),
//                         ],
//                       )
//                           : const DailyData(
//                         isAdmin: false,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
  }
}
