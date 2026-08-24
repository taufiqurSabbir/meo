part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/widget/first_card_body.dart';

class TabViewBody extends StatelessWidget {
  final TabController controller;
  final TabController giftsController;
  final UserEntity? data_;
  final MomentBloc momentBloc;
  final GiftHistoryBloc giftHistoryBloc;
  final CpProfileBloc cpProfileBloc;
  final GetSupporterBloc getSupporterBloc;
  final GetUserIntroBloc getUserIntroBloc;
  final GetBadgesBloc getBadgesBloc;
  final bool isMyProfile;
  final GetReelsBloc getReelsBloc;

  const TabViewBody({
    super.key,
    required this.controller,
    required this.giftsController,
    required this.cpProfileBloc,
    required this.data_,
    required this.getSupporterBloc,
    required this.giftHistoryBloc,
    required this.getUserIntroBloc,
    required this.getBadgesBloc,
    required this.momentBloc,
    required this.getReelsBloc,
    required this.isMyProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorManager.transparent,
      child: TabBarView(
        controller: controller,
        children: [
          ListView(
            shrinkWrap: true,
            padding: context.paddingZero(),
            children: [
              10.hBox,
              Column(
                children: [
                  CpBlockView(
                    myProfile: Methods.isMe(data_?.id.toString() ?? ''),
                    userEntity: data_!,
                    cpProfileBloc: cpProfileBloc,
                  ),
                  20.hBox,
                  SupportersCard(
                    user: data_,
                    getSupporterBloc: getSupporterBloc,
                  ),
                  10.hBox,
                  GiftsTabBarBody(
                    controller: giftsController,
                  ),
                  10.hBox,
                  SizedBox(
                    height: ScreenUtil().screenHeight * 0.5,
                    child: Padding(
                      padding: context.paddingSymmetric(horizontal: 10),
                      child: TabBarView(
                        controller: giftsController,
                        children: [
                          CollectedGifts(
                              userId: data_?.id.toString() ?? '',
                              giftHistoryBloc: giftHistoryBloc),
                          CollectedAchievements(
                              getBadgesBloc: getBadgesBloc,
                              userId: data_?.id.toString() ?? ''),
                          CollectedRides(
                              getUserIntroBloc: getUserIntroBloc,
                              userId: data_?.id.toString() ?? ''),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          BlocBuilder<MomentBloc, MomentStates>(
            bloc: momentBloc,
            builder: (context, state) {
              return HandlingDataWidget(
                reqState: state.myReqState,
                title: StringManager.noMomentsFound.tr(),
                subTitle: StringManager.noMomentsFoundSubTitle.tr(),
                onTap: () {
                  momentBloc.add(FetchMyMomentData(
                      type: '1', userId: data_?.id.toString() ?? ''));
                },
                child: NotificationListener<ScrollNotification>(
                  onNotification: (scrollNotification) {
                    if (scrollNotification is ScrollEndNotification) {
                      final metrics = scrollNotification.metrics;
                      if (metrics.pixels == metrics.maxScrollExtent) {
                        momentBloc
                            .add(AddListenerMyMomentWithoutControllerEvent(
                          userID: data_?.id.toString() ?? '',
                        ));
                      }
                    }
                    return false;
                  },
                  child: ListView(
                      shrinkWrap: true,
                      physics: const ClampingScrollPhysics(),
                      children: state.myMoments.asMap().entries.map((entry) {
                        final index = entry.key;
                        final moment = entry.value;
                        return Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 5.h),
                          child: GestureDetector(
                            onTap: () {
                              di<MomentCommentBloc>().add(
                                FetchMomentComment(
                                  momentId: moment.momentId.toString(),
                                  page: "1",
                                ),
                              );
                              di<GetMomentLikesBloc>().add(
                                GetMomentLikesEvent(
                                  momentId: moment.momentId.toString(),
                                  page: "1",
                                ),
                              );

                              context.pushNamedRoute(
                                Routes.momentContent,
                                arguments: MomentContentParameter(
                                  momentBloc: momentBloc,
                                  currentMoment: moment,
                                  type: MomentType.myMoment,
                                  currentMomentIndex: index,
                                  momentId: moment.momentId,
                                ),
                              );
                            },
                            child: MomentItem(
                              type: '1',
                              momentBloc: momentBloc,
                              momentType: MomentType.myMoment,
                              moment: moment,
                              isProfile: true,
                              currentMomentIndex: index,
                            ),
                          ),
                        );
                      }).toList()),
                ),
              );
            },
          ),
          if (ConstantsManager.isReelsVisible)
            BlocBuilder<GetReelsBloc, GetReelsState>(
              bloc: getReelsBloc,
              builder: (context, state) {
                return MyReelsView(
                  myReelsList: state.myReelsList.toList(),
                  isMyProfile: isMyProfile,
                  controllers: state.myReelsVideoControllers.values.toList(),
                  userId: data_?.id.toString() ?? '',
                  getReelsBloc: getReelsBloc,
                );
              },
            )
        ],
      ),
    );
  }
}
