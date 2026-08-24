import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/reels_viewer/src/widgets/reels_types_tab_bar.dart';
import 'package:general/src/features/auth/domain/entities/profile_room_entity.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_make_follow_unfollow/follow_bloc.dart';
import 'package:general/src/features/profile/presentation/f_f_f_v/bloc/bloc_make_follow_unfollow/follow_event.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/make_like/make_like_bloc.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/view/components/comments_screen/comments_screen.dart';
import '../../../../../../reels_viewer/src/widgets/share_dialog.dart';
import '../../../../auth/domain/entities/user_entity.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key, this.reelId});
  final String? reelId;

  static String curentRealId = '';

  @override
  ReelsScreenState createState() => ReelsScreenState();
}

class ReelsScreenState extends State<ReelsScreen>
    with TickerProviderStateMixin {
  late final TabController tabController;
  late final List<ReelsType> tabs;

  @override
  void initState() {
    super.initState();

    final reelsBloc = di<GetReelsBloc>();
    tabs = [ReelsType.following, ReelsType.forYou];
    reelsBloc.add(const InitializeControllersEvent());
    if (!reelsBloc.state.requestState.isLoaded) {
      reelsBloc.add(const GetReelsEvent(initializeControllers: true));
    }

    tabController =
        TabController(length: tabs.length, initialIndex: 1, vsync: this);
    tabController.addListener(_onTabChanged);

    if (widget.reelId?.isNotEmpty == true) {
      ReelsScreen.curentRealId = widget.reelId ?? "";
      reelsBloc.add(GetOneReelEvent(ReelParam(reelId: widget.reelId!)));
    } else {
      reelsBloc.add(const PageChangedEvent(0, ReelsType.forYou, false));
    }
  }

  void _onTabChanged() {
    final index = tabController.index;
    final reelsBloc = di<GetReelsBloc>();
    final viewerBloc = di<ReelViewerBloc>();

    if (index == 0) {
      reelsBloc.add(const PageChangedEvent(0, ReelsType.following, true));
      if (reelsBloc.state.followingReelsList.isEmpty) {
        viewerBloc.add(PauseReelEvent());
      }
      if (!di<GetReelsBloc>().state.requestFollowingState.isLoaded) {
        di<GetReelsBloc>().add(const GetFollowingReelsEvent());
      }
    } else {
      reelsBloc.add(const PageChangedEvent(0, ReelsType.forYou, true));
      if (reelsBloc.state.reelsList.isEmpty) viewerBloc.add(PauseReelEvent());
    }
  }

  @override
  void dispose() {
    di<GetReelsBloc>().add(const DisposeControllersEvent());
    ReelsScreen.curentRealId = "";
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UploadReelBloc, UploadReelState>(
      bloc: di<UploadReelBloc>(),
      listener: (_, state) {
        if (state.requestState.isLoaded) {
          Methods.showToast(context, message: StringManager.success.tr());
        } else if (state.requestState.isError) {
          Methods.showToast(context,
              message: state.message ?? '', isError: true);
        } else if (state.requestState.isLoading) {
          Methods.showToast(context, isLoading: true);
        }
      },
      child: AnnotatedRegion(
        value: const SystemUiOverlayStyle(
          statusBarColor: ColorManager.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: BlocBuilder<GetReelsBloc, GetReelsState>(
          bloc: di<GetReelsBloc>(),
          builder: (context, state) {
            final height = state.bottomPadding == 0
                ? ScreenUtil().screenHeight
                : ScreenUtil().screenHeight - state.bottomPadding;

            return Material(
              child: Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: height,
                    child: Scaffold(
                      backgroundColor: ColorManager.black,
                      body: Stack(
                        children: [
                          TabBarView(
                            controller: tabController,
                            children: tabs.map((type) {
                              final isForYou = type == ReelsType.forYou;
                              final reels = isForYou
                                  ? state.reelsList.toList()
                                  : state.followingReelsList.toList();

                              return HandlingDataWidget(
                                title: StringManager.noReals.tr(),
                                subTitle: StringManager.noRealsSubTitle.tr(),
                                reqState: isForYou
                                    ? state.requestState
                                    : state.requestFollowingState,
                                titleStyle: context.bodyMedium
                                    .colorExt(ColorManager.whiteColor),
                                onTap: () => di<GetReelsBloc>().add(
                                  isForYou
                                      ? const GetReelsEvent()
                                      : const GetFollowingReelsEvent(),
                                ),
                                child: RefreshIndicator(
                                  onRefresh: () async {
                                    di<GetReelsBloc>()
                                        .add(OnRefreshReelsEvent(filter: type));
                                  },
                                  child: ReelsViewer(
                                    getReelsBloc: di<GetReelsBloc>(),
                                    reelsViewerBloc: di<ReelViewerBloc>(),
                                    filter: type,
                                    isSharedReel: widget.reelId != null,
                                    reelList: reels,
                                    onClickCommentIcon: (reelData) =>
                                        _openComments(context, reelData, type),
                                    onClickShareIcon: (reelData) {
                                      di<ReelViewerBloc>()
                                          .add(PauseReelEvent());
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        builder: (_) =>
                                            ShareDialog(reelEntity: reelData),
                                      );
                                    },
                                    onLike: (reelData) => _handleLike(reelData),
                                    onUnLike: (reelData) =>
                                        _handleLike(reelData),
                                    onClickUserImage: (reelData) {
                                      di<ReelViewerBloc>()
                                          .add(PauseReelEvent());
                                      Methods().userProfileNavigator(
                                        userId: (reelData.user?.id ?? -1)
                                            .toString(),
                                        context: context,
                                      );
                                    },
                                    onFollow: (reelData) =>
                                        _followUser(reelData),
                                    onUnFollow: (reelData) =>
                                        _unfollowUser(reelData),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          PositionedDirectional(
                            top: ConstantsManager.isTempoApp ? 5.h : 25.h,
                            end: 10.w,
                            child: SizedBox(
                              width: ScreenUtil().screenWidth,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  40.wBox,
                                  ReelsTypesTabBar(controller: tabController),
                                  GestureDetector(
                                    onTap: () {
                                      di<ReelViewerBloc>()
                                          .add(PauseReelEvent());
                                      di<UploadReelBloc>()
                                          .add(PickVideoEvent(context));
                                    },
                                    child: ImageWidget(
                                      image: AssetsManager.addReel,
                                      height: 60.h,
                                      width: 40.w,
                                    ),
                                  ),
                                ],
                              ),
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

  void _openComments(
      BuildContext context, ReelsEntity reelData, ReelsType type) {
    di<GetReelsBloc>().add(
        UpdateBottomPaddingEvent(padding: ScreenUtil().screenHeight * 0.46));
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
      ),
      backgroundColor: ColorManager.white,
      barrierColor: ColorManager.transparent,
      elevation: 0,
      isScrollControlled: true,
      enableDrag: false,
      constraints: BoxConstraints(maxHeight: ScreenUtil().screenHeight * 0.65),
      builder: (_) => CommentsScreen(
        currentReel: reelData,
        getReelsBloc: di<GetReelsBloc>(),
        scrollController: ScrollController(),
        reelId: (reelData.id ?? -1).toString(),
        filter: type,
      ),
    ).whenComplete(() {
      di<GetReelsBloc>().add(const UpdateBottomPaddingEvent(padding: 0.0));
    });
  }

  void _handleLike(ReelsEntity reelData) {
    di<MakeLikeBloc>().add(MakeLikeEvent((reelData.id ?? -1).toString()));
  }

  void _followUser(ReelsEntity reelData) {
    di<FollowBloc>().add(FollowEvent(
      userEntity: UserEntity(
        name: reelData.user?.userName ?? '',
        id: reelData.user?.id ?? 0,
        profile: ProfileRoomEntity(image: reelData.user?.profileUrl ?? ''),
      ),
      relationType: RelationType.reels,
    ));
  }

  void _unfollowUser(ReelsEntity reelData) {
    di<FollowBloc>().add(UnFollowEvent(
      userId: (reelData.user?.id ?? 0).toString(),
      relationType: RelationType.reels,
    ));
  }
}
