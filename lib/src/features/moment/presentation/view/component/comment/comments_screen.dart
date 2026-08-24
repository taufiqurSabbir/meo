// import 'package:general/src/features/moment/moment.dart';

// import '../../../../../../core/index.dart';

// class CommentsScreen extends StatefulWidget {
//   final String momentId;
//   final MomentType type;

//   const CommentsScreen({super.key, required this.momentId, required this.type});

//   @override
//   State<CommentsScreen> createState() => _CommentsScreenState();
// }

// class _CommentsScreenState extends State<CommentsScreen> {
//   final _bloc = di<MomentCommentBloc>();
//   TextEditingController controller = TextEditingController();

//   @override
//   void initState() {
//     _bloc.add(FetchMomentComment(momentId: widget.momentId, page: "1"));
//     _bloc
//         .add(AddListenerCommentEvent(momentId: widget.momentId));

//     super.initState();
//   }

//   @override
//   void dispose() {
//     _bloc.add(RemoveListenerCommentEvent(momentId: widget.momentId));
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<MomentCommentBloc, MomentCommentStates>(
//       bloc: _bloc,
//       listener: (context, state) {
//         if (state.addCommentReqState == RequestState.loaded) {
//           // di<MomentBloc>().add(UpdateCommentEvent(
//           //     momentId: int.parse(widget.momentId),
//           //     type: widget.type,
//           //     commentsNum: state.momentsComment.length + 1));
//           _bloc.add(FetchMomentComment(
//               momentId: widget.momentId, page: "1", isLoading: false));
//         }
//       },
//       child: Container(
//         height: MediaQuery.sizeOf(context).height / 1.3,
//         width: MediaQuery.sizeOf(context).width,
//         decoration: BoxDecoration(
//           color: ColorManager.scaffoldBackgroundColor2,
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(20.r),
//             topRight: Radius.circular(20.r),
//           ),
//         ),
//         child: Scaffold(
//           body: Stack(
//             children: [
//               BlocBuilder<MomentCommentBloc, MomentCommentStates>(
//                 bloc: _bloc,
//                 builder: (context, state) {
//                   return HandlingDataWidget(
//                     reqState: state.reqState,
//                     title: StringManager.noMomentsFound.tr(),
//                     subTitle: StringManager.noMomentsFoundSubTitle.tr(),
//                     onTap: () {
//                       _bloc.add(FetchMomentComment(
//                           momentId: widget.momentId, page: "1"));
//                     },
//                     child: ListView.builder(
//                       physics: const BouncingScrollPhysics(),
//                       itemCount: state.momentsComment.length,
//                       itemBuilder: (context, index) {
//                         return Container(
//                           padding: const EdgeInsets.all(10),
//                           margin: const EdgeInsets.all(10),
//                           decoration: BoxDecoration(
//                             color: ColorManager.white,
//                             borderRadius: BorderRadius.circular(10.r),
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.start,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               UserImage(
//                                 image:
//                                     state.momentsComment[index].userProfilePic,
//                                 //frame: state.momentsComment[index].frame,
//                                 // frameSize: 65.w,
//                                 imageSize: 45.w,
//                                 // positionedBottom: 13,
//                                 boxFit: BoxFit.fill,
//                               ),
//                               5.wBox,
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 mainAxisAlignment: MainAxisAlignment.start,
//                                 children: [
//                                   TextWidget(
//                                     state.momentsComment[index].userName,
//                                     style: context.bodySmall.w600
//                                         .colorExt(ColorManager.black)
//                                         .size(13.sp),
//                                   ),
//                                   5.hBox,
//                                   TextWidget(
//                                     DateFormat("dd MMMM y hh:mm a",
//                                             Methods().getAppLanguage(context))
//                                         .format(DateTime.parse(state
//                                                 .momentsComment[index]
//                                                 .commentTime)
//                                             .toLocal()),
//                                     style: context.bodyLarge.w500
//                                         .colorExt(ColorManager.black)
//                                         .size(12.sp),
//                                   ),
//                                   5.hBox,
//                                   TextWidget(
//                                     state.momentsComment[index].comment,
//                                     style: context.bodyLarge.w500
//                                         .colorExt(ColorManager.black)
//                                         .size(12.sp),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//                   );
//                 },
//               ),
//               Positioned(
//                 bottom: 0,
//                 child: Padding(
//                   padding: const EdgeInsets.all(15),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       SizedBox(
//                         height: 60.h,
//                         width: MediaQuery.sizeOf(context).width - 70.w,
//                         child: TextInputWidget(
//                           StringManager.send.tr(),
//                           controller: controller,
//                           fillColor: ColorManager.white,
//                         ),
//                       ),
//                       15.wBox,
//                       InkWell(
//                         onTap: () {
//                           if (controller.text.isNotEmpty) {
//                             _bloc.add(AddMomentComment(
//                                 momentId: widget.momentId,
//                                 comment: controller.text));
//                             controller.clear();
//                           }
//                         },
//                         child: Image.asset(
//                           AssetsManager.send,
//                           scale: 2.5,
//                           color: ColorManager.primary,
//                         ),
//                       )
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
