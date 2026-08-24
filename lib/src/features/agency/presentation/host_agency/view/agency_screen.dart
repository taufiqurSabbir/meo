// import 'package:general/src/core/index.dart';
//
// import '../../../agency.dart';
//
// class NewAgencyScreen extends StatefulWidget {
//   const NewAgencyScreen({super.key});
//
//   @override
//   State<NewAgencyScreen> createState() => _NewAgencyScreenState();
// }
//
// class _NewAgencyScreenState extends State<NewAgencyScreen>
//     with TickerProviderStateMixin {
//   final _requestsBloc = di<AgencyRequestsBloc>();
//   late final TabController controller;
//
//   @override
//   void initState() {
//     controller = TabController(
//         length: (StringManager.userType[2]! || StringManager.userType[4]!)
//             ? 4
//             : (di<InformationAgencyBloc>().state.data?.userStates ?? 0) == 1
//                 ? 3
//                 : 2,
//         vsync: this);
//     controller.addListener(_listener);
//     super.initState();
//   }
//
//   void _listener() {
//     if (controller.index == 1 && !_requestsBloc.state.requestsState.isLoaded) {
//       _requestsBloc.add(
//           const AgencyRequestsEvent(type: 'application', isFirstLoading: true));
//     }
//
//     if (controller.index == 2 && !_requestsBloc.state.recordsState.isLoaded) {
//       _requestsBloc
//           .add(const AgencyRequestsEvent(type: 'record', isFirstLoading: true));
//     }
//   }
//
//   @override
//   void dispose() {
//     controller.removeListener(_listener);
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(
//         body: AgencyManagerScreen(
//     )
//
//         // (StringManager.userType[2]! || StringManager.userType[4]!)
//         //     ? AgencyManagerScreen(
//         //         controller: controller,
//         //       )
//         //     :
//         // AgencyMemberScreen(
//         //         controller: controller,
//         //       )
//         );
//   }
// }
