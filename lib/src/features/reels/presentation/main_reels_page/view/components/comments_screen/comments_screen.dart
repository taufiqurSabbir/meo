import 'package:general/src/features/reels/domain/entities/reel_entity.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/get_comments/get_comments_bloc.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/get_reels/get_reels_bloc.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/make_comments/make_comments_bloc.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/view/components/comments_screen/widgets/comment_item.dart';

import '../../../../../../../core/index.dart';

class CommentsScreen extends StatefulWidget {
  final String reelId;
  final ReelsType filter;
  final ReelsEntity currentReel;
  final ScrollController scrollController; // NEW
  final GetReelsBloc getReelsBloc;

  const CommentsScreen({
    required this.reelId,
    required this.scrollController,
    required this.currentReel,
    required this.filter,
    required this.getReelsBloc,
    super.key,
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  late TextEditingController textController;

  // late FocusNode focusNode;
  final PageController _pageController = PageController();
  final List<String> emojis = ["😁", "😍", "😂", "😳", "😏", "😅", "🥺", "😌"];

  void _addEmoji(String emoji) {
    textController.text = textController.text + emoji;
  }

  @override
  void initState() {
    textController = TextEditingController();
    di<GetCommentsBloc>().add(GetCommentsEvent(
        param: ReelParam(reelId: widget.reelId), isLoading: true));
    di<GetCommentsBloc>().add(AddListenerCommentEvent(reelId: widget.reelId));

    // focusNode = FocusNode();

    // focusNode.addListener(() {
    //   if (focusNode.hasFocus) {
    //     widget.controller.animatePanelToPosition(
    //       1.0,
    //       duration: const Duration(milliseconds: 200),
    //       curve: Curves.easeInOut,
    //     );
    //   }
    // });

    super.initState();
  }

  @override
  void dispose() {
    textController.dispose();
    // focusNode.dispose();
    _pageController.dispose();
    di<GetCommentsBloc>()
        .add(RemoveListenerCommentEvent(reelId: widget.reelId));

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return BlocBuilder<GetCommentsBloc, GetCommentsState>(
      bloc: di<GetCommentsBloc>(),
      builder: (context, state) {
        return AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    50.wBox,
                    TextWidget(
                      "${widget.currentReel.commentCount ?? 0} ${StringManager.comments.tr()}",
                      style: context.bodyMedium.bold.size(14),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                            // widget.controller.close();
                          },
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: HandlingDataWidget(
                  subTitle: StringManager.reelsNoCommentsTitle.tr(),
                  title: StringManager.comments.tr(),
                  reqState: state.requestState,
                  onTap: () => di<GetCommentsBloc>().add(GetCommentsEvent(
                      param: ReelParam(reelId: widget.reelId),
                      isLoading: true)),
                  child: ListView.builder(
                    controller: state.scrollControllerComments,
                    padding: EdgeInsets.zero,
                    itemCount: state.commentsList.length,
                    itemBuilder: (context, index) {
                      return CommentItem(
                          commentEntity: state.commentsList[index]);
                    },
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.only(
                  bottom: bottomInset > 0 ? 8 : 8,
                  top: 8.h,
                  left: 10.w,
                  right: 10.w,
                ),
                width: ScreenUtil().screenWidth,
                decoration: const BoxDecoration(
                  color: ColorManager.white,
                  border: Border(
                      top: BorderSide(
                          color: ColorManager.greyColor, width: 0.35)),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 50,
                      child: ListView.builder(
                        controller: _pageController,
                        scrollDirection: Axis.horizontal,
                        itemCount: emojis.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () => _addEmoji(emojis[index]),
                            child: Padding(
                              padding: context.paddingSymmetric(horizontal: 10),
                              child: TextWidget(
                                emojis[index],
                                style: context.bodyMedium.bold.size(25),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        UserImage(
                          image: MyDataModel.getInstance().profile?.image ?? '',
                          imageSize: 38.w,
                        ),
                        12.wBox,
                        Expanded(
                          child: SizedBox(
                            height: 45.h,
                            child: TextInputWidget(
                              maxLength: 255,
                              StringManager.reelsAddComment.tr(),

                              suffixIconConstraints: BoxConstraints(
                                  maxHeight: 30.h, maxWidth: 55.w),
                              suffixIcon: InkWell(
                                onTap: () {
                                  if (textController.text.isNotEmpty) {
                                    di<MakeCommentsBloc>().add(
                                        MakeCommentsEvent(
                                            ReelParam(
                                                reelId: widget.reelId,
                                                comment: textController.text),
                                            widget.filter,
                                            widget.getReelsBloc));
                                    textController.clear();
                                  }
                                },
                                child: Container(
                                  width: 50.w,
                                  height: 28.h,
                                  margin: context.paddingOnly(end: 10),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.rectangle,
                                    color: ColorManager.redIcons,
                                    borderRadius: 20.radius,
                                  ),
                                  child: const Icon(Icons.arrow_upward_rounded,
                                      size: 20, color: ColorManager.white),
                                ),
                              ),
                              controller: textController,
                              // focusNode: focusNode,
                              fillColor: ColorManager.offWhite,
                              hintStyle: context.bodyMedium
                                  .colorExt(ColorManager.lightBlackChat),
                              textColor: ColorManager.blackColor,
                              cursorColor: ColorManager.black,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 5),
                            ),
                          ),
                        ),
                        /*   12.wBox,
                        InkWell(
                          onTap: () {
                            if (textController.text.isNotEmpty) {
                              di<MakeCommentsBloc>().add(MakeCommentsEvent(
                                ReelParam(
                                    reelId: widget.reelId,
                                    comment: textController.text),
                              ));
                              textController.clear();
                            }
                          },
                          child: Image.asset(
                            AssetsManager.send,
                            scale: 20,
                            color: ColorManager.primary,
                          ),
                        ),
                       */ // 150.hBox,
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// import 'package:sliding_up_panel/sliding_up_panel.dart';
// import 'package:general/src/features/reels/presentation/main_reels_page/bloc/get_comments/get_comments_bloc.dart';
// import 'package:general/src/features/reels/presentation/main_reels_page/bloc/make_comments/make_comments_bloc.dart';
// import 'package:general/src/features/reels/presentation/main_reels_page/view/components/comments_screen/widgets/comment_item.dart';

// import '../../../../../../../core/index.dart';

// class CommentsScreen extends StatefulWidget {
//   final String reelId;
//   final PanelController controller;

//   const CommentsScreen(
//       {required this.reelId, required this.controller, super.key});

//   @override
//   State<CommentsScreen> createState() => _CommentsScreenState();
// }

// class _CommentsScreenState extends State<CommentsScreen> {
//   late TextEditingController controller;

//   @override
//   void initState() {
//     controller = TextEditingController();

//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<GetCommentsBloc, GetCommentsState>(
//       bloc: di<GetCommentsBloc>(),
//       builder: (context, state) {
//         return Column(
//           children: [
//             // 10.hBox,
//             // Container(
//             //   width: ScreenUtil().screenWidth * 0.1,
//             //   height: ScreenUtil().screenHeight * 0.01,
//             //   decoration: BoxDecoration(
//             //       color: ColorManager.black.withOpacity(0.2),
//             //       borderRadius: 20.radius),
//             // ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 Expanded(child: Text("")),
//                 Expanded(
//                   child: TextWidget(
//                     state.commentsList.isNotEmpty
//                         ? "${state.commentsList.length} ${StringManager.comments.tr()}"
//                         : StringManager.comments.tr(),
//                     style: context.bodyMedium.bold.size(14),
//                   ),
//                 ),
//                 IconButton(
//                     onPressed: () {
//                       widget.controller.close();
//                     },
//                     icon: const Icon(
//                       Icons.close,
//                       size: 18,
//                     ))
//               ],
//             ),
//             10.hBox,
//             SizedBox(
//                 height: ScreenUtil().screenHeight * 0.3,
//                 child: HandlingDataWidget(
//                   subTitle: StringManager.reelsNoCommentsTitle.tr(),
//                   title: StringManager.reelsNoCommentsSubTitle.tr(),
//                   reqState: state.requestState,
//                   onTap: () => di<GetCommentsBloc>()
//                       .add(GetCommentsEvent(ReelParam(reelId: widget.reelId))),
//                   child: ListView.builder(
//                     itemCount: state.commentsList.length,
//                     shrinkWrap: true,
//                     itemBuilder: (context, index) {
//                       return CommentItem(
//                         commentEntity: state.commentsList[index],
//                       );
//                     },
//                   ),
//                 )),
//             Container(
//               padding: EdgeInsets.only(
//                   bottom: MediaQuery.of(context).viewInsets.bottom * 25,
//                   top: 8.h,
//                   left: 10.w,
//                   right: 10.w),
//               width: ScreenUtil().screenWidth,
//               decoration: const BoxDecoration(
//                 color: ColorManager.white,
//                 borderRadius: BorderRadius.only(
//                   topRight: Radius.circular(10),
//                   topLeft: Radius.circular(10),
//                 ),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   UserImage(
//                     image: MyDataModel.getInstance().profile?.image ?? '',
//                     imageSize: 40.w,
//                   ),
//                   12.wBox,
//                   Expanded(
//                     child: TextInputWidget(
//                       StringManager.reelsAddComment.tr(),
//                       controller: controller,
//                       fillColor: ColorManager.offWhite,
//                       hintStyle: context.bodyMedium
//                           .colorExt(ColorManager.lightBlackChat),
//                       textColor: ColorManager.black,
//                       cursorColor: ColorManager.black,
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(30),
//                         borderSide: BorderSide.none,
//                       ),
//                       contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 15, vertical: 5),
//                     ),
//                   ),
//                   12.wBox,
//                   InkWell(
//                     onTap: () {
//                       if (controller.text.isNotEmpty) {
//                         di<MakeCommentsBloc>().add(MakeCommentsEvent(ReelParam(
//                             reelId: widget.reelId, comment: controller.text)));

//                         controller.clear();
//                       }
//                     },
//                     child: Image.asset(
//                       AssetsManager.send,
//                       scale: 20,
//                       color: ColorManager.primary,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
