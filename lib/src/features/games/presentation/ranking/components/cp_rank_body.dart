/*
part of '../rank_screen.dart';

class CpRankBody extends StatefulWidget {
  final TabController controller;
  final TabController rankController;
  final CpEntity? usersRankDay;
  final RequestState reqStateDay;
  final CpEntity? usersRankWeak;
  final RequestState reqStateWeak;
  final CpEntity? usersRankMonth;
  final RequestState reqStateMonth;
  final int index;
  final String imageRank;
  final Color color;

  const CpRankBody({
    super.key,
    required this.controller,
    required this.rankController,
    required this.usersRankDay,
    required this.reqStateDay,
    required this.usersRankWeak,
    required this.reqStateWeak,
    required this.usersRankMonth,
    required this.reqStateMonth,
    required this.index,
    required this.imageRank,
    required this.color,
  });

  @override
  State<CpRankBody> createState() => _CpRankBodyState();
}

class _CpRankBodyState extends State<CpRankBody> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        15.hBox,
        InnerTabBar(
          tabController: widget.controller,
          color: widget.color,
          index: widget.index,
        ),
        7.5.hBox,
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification notification) {
              if (notification is OverscrollNotification) {
                if ((notification.dragDetails?.delta.dx ?? 0) < 0 &&
                    widget.rankController.index !=
                        widget.rankController.length - 1 &&
                    widget.controller.index == widget.controller.length - 1) {
                  widget.rankController.animateTo(widget.index + 1);
                }
                if ((notification.dragDetails?.delta.dx ?? 0) > 0 &&
                    widget.rankController.index != 0 &&
                    widget.controller.index == 0) {
                  widget.rankController.animateTo(widget.index - 1);
                }
              }
              return true;
            },
            child: TabBarView(
              controller: widget.controller,
              children: [
                HandlingDataWidget(
                  reqState: widget.reqStateDay,
                  title: StringManager.noUsersToday,
                  subTitle: StringManager.noUsersTodayMsg,
                  onTap: () {},
                  child: Stack(
                    children: [
                      CustomScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: context.paddingSymmetric(horizontal: 20),
                              child: TopThreeBodyCp(
                                indexTap:widget.index,
                                      usersEntity:
                                          widget.usersRankDay?.firstThree ?? [],
                                      imageRank: widget.imageRank,
                                    ),
                            ),
                          ),
                          if ((widget.usersRankDay?.others ?? [])
                              .isNotEmpty)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: context
                                    .paddingSymmetric(horizontal: 20)
                                    .copyWith(top: 50),
                                child: RankContainerWidgetCp(
                                  usersRank: widget.usersRankMonth,
                                  bgColor: const Color(0xFF7C7045),
                                  indexTap: widget.index,
                                  isSender: widget.index == 0,
                                ),
                              ),
                            ),
                        ],
                      ),
                      // Positioned(
                      //   left: 0,
                      //   right: 0,
                      //   bottom: 0,
                      //   child: BottomUserCpWidget(
                      //     userEntity: widget.usersRankDay?.user,
                      //   ),
                      // )
                    ],
                  ),
                ),
                HandlingDataWidget(
                  reqState: widget.reqStateWeak,
                  title: StringManager.noUsersWeekly,
                  subTitle: StringManager.noUsersWeeklyMsg,
                  onTap: () {},
                  child: Stack(
                    children: [
                      CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: context.paddingSymmetric(horizontal: 20),
                              child:TopThreeBodyCp(
                                indexTap:widget.index,
                                usersEntity:
                                widget.usersRankDay?.firstThree??[],
                                imageRank: widget.imageRank,
                              ),
                            ),
                          ),
                          if ((widget.usersRankWeak?.others ?? [])
                              .isNotEmpty)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: context
                                    .paddingSymmetric(horizontal: 25)
                                    .copyWith(top: 50.h),
                                child: RankContainerWidgetCp(
                                  usersRank: widget.usersRankMonth,
                                  bgColor: const Color(0xFF7C7045),
                                  indexTap: widget.index,
                                  isSender: widget.index == 0,
                                ),
                              ),
                            ),
                        ],
                      ),
                      // Positioned(
                      //   left: 0,
                      //   right: 0,
                      //   bottom: 0,
                      //   child: BottomUserCpWidget(
                      //     userEntity: widget.usersRankWeak?.user,
                      //   ),
                      // ),
                    ],
                  ),
                ),
                HandlingDataWidget(
                  reqState: widget.reqStateMonth,
                  title: StringManager.noUsersMonthly,
                  subTitle: StringManager.noUsersMonthlyMsg,
                  onTap: () {},
                  child: Stack(
                    children: [
                      CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: context.paddingSymmetric(horizontal: 20),
                              child: TopThreeBodyCp(
                                indexTap:widget.index,
                                usersEntity:
                                widget.usersRankMonth?.firstThree ?? [],
                                imageRank: widget.imageRank,
                              ),
                            ),
                          ),
                          if ((widget.usersRankMonth?.others ?? [])
                              .isNotEmpty)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: context
                                    .paddingSymmetric(horizontal: 25)
                                    .copyWith(top: 50.h),
                                child: RankContainerWidgetCp(
                                  usersRank: widget.usersRankMonth,
                                  bgColor: const Color(0xFF7C7045),
                                  indexTap: widget.index,
                                  isSender: widget.index == 0,
                                ),
                              ),
                            ),
                        ],
                      ),
                      // Positioned(
                      //   left: 0,
                      //   right: 0,
                      //   bottom: 0,
                      //   child: BottomUserCpWidget(
                      //     userEntity: widget.usersRankMonth?.user,
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
*/
