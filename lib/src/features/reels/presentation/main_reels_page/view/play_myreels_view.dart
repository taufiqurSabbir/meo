import 'dart:developer';

import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/auth/domain/entities/profile_room_entity.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_make_follow_unfollow/follow_bloc.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_make_follow_unfollow/follow_event.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/make_like/make_like_bloc.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/view/components/comments_screen/comments_screen.dart';
import '../../../../../../reels_viewer/src/widgets/share_dialog.dart';
import '../../../../auth/domain/entities/user_entity.dart';

class PlayMyReelsView extends StatefulWidget {
  const PlayMyReelsView({
    super.key,
    required this.param,
    required this.getReelsBloc,
    required this.reelViewerBloc,
  });
  final PlayMyReelParam param;
  final GetReelsBloc getReelsBloc;
  final ReelViewerBloc reelViewerBloc;

  @override
  PlayMyReelsViewState createState() => PlayMyReelsViewState();
}

class PlayMyReelsViewState extends State<PlayMyReelsView>
    with TickerProviderStateMixin {
  @override
  void initState() {
    widget.getReelsBloc
        .add(PageChangedEvent(widget.param.index, ReelsType.myReels, false));

    widget.getReelsBloc.add(const InitializeControllersEvent());

    super.initState();
  }

  @override
  void dispose() {
    widget.getReelsBloc.add(const DisposeControllersEvent());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UploadReelBloc, UploadReelState>(
      bloc: di<UploadReelBloc>(),
      listener: (_, state1) {
        // if (state1.requestState.isLoaded) {
        //   Methods.showToast(context, message: StringManager.success.tr());
        // } else if (state1.requestState.isError) {
        //   Methods.showToast(context,
        //       message: state1.message ?? '', isError: true);
        // } else if (state1.requestState.isLoading) {
        //   Methods.showToast(context, isLoading: true);
        // }
      },
      child: AnnotatedRegion(
        value: const SystemUiOverlayStyle(
          statusBarColor: ColorManager.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: BlocBuilder<GetReelsBloc, GetReelsState>(
          bloc: widget.getReelsBloc,
          builder: (context, state) {
            return Material(
              child: Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: state.bottomPadding == 0
                        ? ScreenUtil().screenHeight
                        : ScreenUtil().screenHeight - state.bottomPadding,
                    child: Scaffold(
                      backgroundColor: ColorManager.black,
                      body: Stack(
                        children: [
                          HandlingDataWidget(
                            title: StringManager.noReals.tr(),
                            reqState: state.requestFollowingState,
                            subTitle: StringManager.noRealsSubTitle.tr(),
                            titleStyle: context.bodyMedium
                                .colorExt(ColorManager.whiteColor),
                            onTap: () {
                              widget.getReelsBloc
                                  .add(GetMyReels(userId: widget.param.userId));
                            },
                            child: ReelsViewer(
                              getReelsBloc: widget.getReelsBloc,
                              reelsViewerBloc: widget.reelViewerBloc,
                              filter: ReelsType.myReels,
                              isSharedReel: false,
                              reelList: state.myReelsList.toList(),
                              onClickCommentIcon: (reelData) {
                                widget.getReelsBloc.add(
                                    UpdateBottomPaddingEvent(
                                        padding:
                                            ScreenUtil().screenHeight * 0.46));

                                showModalBottomSheet(
                                  context: context,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(10),
                                      topRight: Radius.circular(10),
                                    ),
                                  ),
                                  backgroundColor: ColorManager.white,
                                  barrierColor: ColorManager.transparent,
                                  elevation: 0,
                                  isScrollControlled: true,
                                  enableDrag: false,
                                  constraints: BoxConstraints(
                                    maxHeight: ScreenUtil().screenHeight * 0.65,
                                    minHeight: 0,
                                  ),
                                  builder: (BuildContext context) {
                                    return CommentsScreen(
                                      currentReel: reelData,
                                      getReelsBloc: widget.getReelsBloc,
                                      scrollController: ScrollController(),
                                      reelId: (reelData.id ?? -1).toString(),
                                      filter: ReelsType.myReels,
                                    );
                                  },
                                ).whenComplete(() {
                                  widget.getReelsBloc.add(
                                      const UpdateBottomPaddingEvent(
                                          padding: 0.0));
                                });
                              },
                              onClickShareIcon: (reelData) async {
                                widget.reelViewerBloc.add(PauseReelEvent());
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  builder: (context) => ShareDialog(
                                    reelEntity: reelData,
                                  ),
                                );
                              },
                              onLike: (reelData) {
                                di<MakeLikeBloc>().add(MakeLikeEvent(
                                    (reelData.id ?? -1).toString()));
                              },
                              onUnLike: (reelData) {
                                di<MakeLikeBloc>().add(MakeLikeEvent(
                                    (reelData.id ?? -1).toString()));
                              },
                              onClickUserImage: (reelData) {
                                log(' widget.reelViewerBloc.add(PauseReelEvent())');
                                widget.reelViewerBloc.add(PauseReelEvent());
                                Methods().userProfileNavigator(
                                    userId:
                                        (reelData.user?.id ?? -1).toString(),
                                    context: context);
                              },
                              onFollow: (reelData) {
                                di<FollowBloc>().add(
                                  FollowEvent(
                                    userEntity: UserEntity(
                                      name: reelData.user?.userName ?? '',
                                      id: reelData.user?.id ?? 0,
                                      profile: ProfileRoomEntity(
                                        image: reelData.user?.profileUrl ?? '',
                                      ),
                                    ),
                                    relationType: RelationType.reels,
                                  ),
                                );
                              },
                              onUnFollow: (reelData) {
                                di<FollowBloc>().add(
                                  UnFollowEvent(
                                    userId: (reelData.user?.id ?? 0).toString(),
                                    relationType: RelationType.reels,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
