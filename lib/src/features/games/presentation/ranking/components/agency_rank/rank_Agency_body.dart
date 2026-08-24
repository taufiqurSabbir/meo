import 'package:general/src/core/index.dart';
import 'package:general/src/features/games/domain/entities/agency_ranking_entity.dart';
import 'package:general/src/features/games/presentation/ranking/components/agency_rank/agency_rank_container_widget.dart';
import 'package:general/src/features/games/presentation/ranking/components/agency_rank/top_three_agency_widget.dart';
import 'package:general/src/features/games/presentation/ranking/rank_screen.dart';

class RankAgencyBody extends StatefulWidget {
  final TabController controller;
  final TabController rankController;
  final RequestState reqStateDay;
  final RequestState reqStateWeak;
  final RequestState reqStateMonth;
  final int index;
  final String imageRank;
  final Color color;
  final List<AgencyRankingEntity>? usersAgencyRankDay;
  final List<AgencyRankingEntity>? usersAgencyRankWeek;
  final List<AgencyRankingEntity>? usersAgencyRankMonth;
  final VoidCallback? onTapDay;
  final VoidCallback? onTapWeek;
  final VoidCallback? onTapMonthly;
  final bool isPhoto;

  const RankAgencyBody({
    super.key,
    required this.controller,
    required this.rankController,
    required this.usersAgencyRankDay,
    required this.reqStateDay,
    required this.usersAgencyRankWeek,
    required this.reqStateWeak,
    required this.usersAgencyRankMonth,
    required this.reqStateMonth,
    required this.index,
    required this.imageRank,
    required this.color,
    required this.onTapDay,
    required this.onTapWeek,
    required this.onTapMonthly,
    required this.isPhoto,
  });

  @override
  State<RankAgencyBody> createState() => _RankAgencyBodyState();
}

class _RankAgencyBodyState extends State<RankAgencyBody> {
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
                  widget.rankController.animateTo(widget.index + 1,
                      curve: Curves.decelerate,
                      duration: const Duration(milliseconds: 200));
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
                  reqState: widget.reqStateDay == RequestState.empty
                      ? RequestState.loaded
                      : widget.reqStateDay,
                  title: StringManager.noUsersToday,
                  subTitle: StringManager.noUsersTodayMsg,
                  onTap: widget.onTapDay,
                  child: Stack(
                    children: [
                      RefreshIndicatorWidget(
                        onRefresh: () async {
                          widget.onTapDay!();
                        },
                        child: CustomScrollView(
                          slivers: [
                            // const SliverToBoxAdapter(
                            //   child: RankTimer(
                            //     index: 1,
                            //     countdownType: CountdownType.weekly,
                            //   ),
                            // ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding:
                                    context.paddingSymmetric(horizontal: 20),
                                child:

                                ValueListenableBuilder<int>(
                                  valueListenable: RankScreenState.innerTabNotifier,
                                  builder: (context, innerIndex, _) {
                                    return   TopThreeAgencyWidget(
                                      agencyEntity:
                                      (widget.usersAgencyRankDay?.length ?? 0) <
                                          3
                                          ? widget.usersAgencyRankDay ?? []
                                          : widget.usersAgencyRankDay!
                                          .take(3)
                                          .toList(),
                                      imageRank: widget.imageRank,
                                      isCharm: widget.index == 0,
                                      isCp: widget.index == 3,
                                      isWealth: widget.index == 1,
                                      isPhoto:  innerIndex != 0, // ✅ dynamic & performant
                                    );

                                  },
                                ),


                              ),
                            ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: context
                                    .paddingSymmetric(horizontal: 00)
                                    .copyWith(top: 10),
                                child: AgencyRankContainerWidget(
                                  agenciesEntity:
                                      widget.usersAgencyRankDay != null
                                          ? widget.usersAgencyRankDay!
                                              .skip(3)
                                              .toList()
                                          : [],
                                  bgColor: const Color(0xFF7C7045),
                                  isCp: widget.index == 3,
                                  isSender: widget.index == 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                HandlingDataWidget(
                  reqState: widget.reqStateWeak == RequestState.empty
                      ? RequestState.loaded
                      : widget.reqStateWeak,
                  title: StringManager.noUsersWeekly,
                  subTitle: StringManager.noUsersWeeklyMsg,
                  onTap: widget.onTapWeek,
                  child: Stack(
                    children: [
                      RefreshIndicatorWidget(
                        onRefresh: () async {
                          widget.onTapWeek!();
                        },
                        child: CustomScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          slivers: [
                            // const SliverToBoxAdapter(
                            //   child: RankTimer(
                            //     index: 1,
                            //     countdownType: CountdownType.daily,
                            //   ),
                            // ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding:
                                    context.paddingSymmetric(horizontal: 20),
                                child:
                                ValueListenableBuilder<int>(
                                  valueListenable: RankScreenState.innerTabNotifier,
                                  builder: (context, innerIndex, _) {
                                    return   TopThreeAgencyWidget(
                                      agencyEntity:
                                      (widget.usersAgencyRankWeek?.length ??
                                          0) <
                                          3
                                          ? widget.usersAgencyRankWeek ?? []
                                          : widget.usersAgencyRankWeek!
                                          .take(3)
                                          .toList(),
                                      imageRank: widget.imageRank,
                                      isCharm: widget.index == 0,
                                      isCp: widget.index == 3,
                                      isWealth: widget.index == 1,
                                      isPhoto:  innerIndex != 1, // ✅ dynamic & performant
                                    );

                                  },
                                ),


                              ),
                            ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: context
                                    .paddingSymmetric(horizontal: 0)
                                    .copyWith(top: 10),
                                child: AgencyRankContainerWidget(
                                  agenciesEntity:
                                      widget.usersAgencyRankWeek != null
                                          ? widget.usersAgencyRankWeek!
                                              .skip(3)
                                              .toList()
                                          : [],
                                  bgColor: const Color(0xFF7C7045),
                                  isCp: widget.index == 3,
                                  isSender: widget.index == 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                HandlingDataWidget(
                  reqState: widget.reqStateMonth == RequestState.empty
                      ? RequestState.loaded
                      : widget.reqStateMonth,
                  title: StringManager.noUsersMonthly,
                  subTitle: StringManager.noUsersMonthlyMsg,
                  onTap: widget.onTapMonthly,
                  child: Stack(
                    children: [
                      RefreshIndicatorWidget(
                        onRefresh: () async {
                          widget.onTapMonthly!();
                        },
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            // const SliverToBoxAdapter(
                            //   child: RankTimer(
                            //     index: 1,
                            //     countdownType: CountdownType.monthly,
                            //   ),
                            // ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding:
                                    context.paddingSymmetric(horizontal: 20),
                                child:

                                ValueListenableBuilder<int>(
                                  valueListenable: RankScreenState.innerTabNotifier,
                                  builder: (context, innerIndex, _) {
                                    return                                 TopThreeAgencyWidget(
                                      agencyEntity:
                                      (widget.usersAgencyRankMonth?.length ??
                                          0) <
                                          3
                                          ? widget.usersAgencyRankMonth ?? []
                                          : widget.usersAgencyRankMonth!
                                          .take(3)
                                          .toList(),
                                      imageRank: widget.imageRank,
                                      isCharm: widget.index == 0,
                                      isCp: widget.index == 3,
                                      isWealth: widget.index == 1,
                                      isPhoto:  innerIndex != 2, // ✅ dynamic & performant
                                    );


                                  },
                                ),


                              ),
                            ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: context
                                    .paddingSymmetric(horizontal: 00)
                                    .copyWith(top: 10),
                                child: AgencyRankContainerWidget(
                                  agenciesEntity:
                                      widget.usersAgencyRankMonth != null
                                          ? widget.usersAgencyRankMonth!
                                              .skip(3)
                                              .toList()
                                          : [],
                                  bgColor: const Color(0xFF7C7045),
                                  isCp: widget.index == 3,
                                  isSender: widget.index == 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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
