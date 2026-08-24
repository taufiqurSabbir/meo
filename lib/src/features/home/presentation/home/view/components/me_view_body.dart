part of 'package:general/src/features/home/presentation/home/view/home_page.dart';

class _MeViewBody extends StatefulWidget {
  const _MeViewBody({required this.bloc, required this.controller});
  final TabController controller;
  final HomeBloc bloc;

  @override
  State<_MeViewBody> createState() => _MeViewBodyState();
}

class _MeViewBodyState extends State<_MeViewBody>
    with TickerProviderStateMixin {
  late final TabController _controller;

  @override
  void initState() {
    _controller = TabController(length: 3, vsync: this, initialIndex: 1);
    if (!widget.bloc.state.reqStateFollow.isLoaded) {
      widget.bloc.add(const FetchFollowRoomsEvent());
    }
    _controller.addListener(_listener);
    widget.bloc.add(const LastCreateLAddListenerEvent());
    widget.bloc.add(const FriendsLAddListenerEvent());
    super.initState();
  }

  @override
  void dispose() {
    _controller.removeListener(_listener);
    _controller.dispose();
    widget.bloc.add(const FriendsRemoveListenerEvent());
    widget.bloc.add(const LastCreateRemoveListenerEvent());
    super.dispose();
  }

  void _listener() {
    if (_controller.index == 0) {
      if (!widget.bloc.state.reqStateFriends.isLoaded) {
        widget.bloc.add(const FetchFriendsRoomsEvent());
      }
    }
    if (_controller.index == 1) {
      if (!widget.bloc.state.reqStateFollow.isLoaded) {
        widget.bloc.add(const FetchFollowRoomsEvent());
      }
    }
    if (_controller.index == 2) {
      if (!widget.bloc.state.reqStateLastCreate.isLoaded) {
        widget.bloc.add(const FetchLastCreateRoomsEvent());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is OverscrollNotification) {
          if ((notification.dragDetails?.delta.dx ?? 0) < 0 &&
              _controller.index == _controller.length - 1) {
            widget.controller.animateTo(1);
          }
        }
        return true;
      },
      child: DefaultTabController(
        length: 3,
        initialIndex: 1,
        child: RefreshIndicatorWidget(
          onRefresh: () async {
            di<FetchMyRoomDataBloc>().add(const FetchMyRoomDataEvent());
            if (_controller.index == 0) {
              widget.bloc.add(const FetchFriendsRoomsEvent());
            }
            if (_controller.index == 1) {
              widget.bloc.add(const FetchFollowRoomsEvent());
            }
            if (_controller.index == 2) {
              widget.bloc.add(const FetchLastCreateRoomsEvent());
            }
          },
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      const MyRoomCard(),
                      _MeTabBarBody(controller: _controller),
                      15.hBox,
                    ],
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _controller,
              children: [
                _rooms(
                  reqState: widget.bloc.state.reqStateFriends,
                  list: widget.bloc.state.friends,
                  scrollController: widget.bloc.state.friendsScrollCtrl,
                  onFetch: () =>
                      widget.bloc.add(const FetchFriendsRoomsEvent()),
                ),
                _rooms(
                  reqState: widget.bloc.state.reqStateFollow,
                  list: widget.bloc.state.follow,
                  scrollController: widget.bloc.state.followScrollCtrl,
                  onFetch: () => widget.bloc.add(const FetchFollowRoomsEvent()),
                ),
                _rooms(
                  reqState: widget.bloc.state.reqStateLastCreate,
                  list: widget.bloc.state.lastCreate,
                  scrollController: widget.bloc.state.lastCreateScrollCtrl,
                  onFetch: () =>
                      widget.bloc.add(const FetchLastCreateRoomsEvent()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _rooms({
  required RequestState reqState,
  required List<RoomEntity> list,
  required ScrollController scrollController,
  required VoidCallback onFetch,
}) {
  return HandlingDataWidget(
    reqState: reqState,
    title: StringManager.noRooms.tr(),
    subTitle: StringManager.noRoomsMsg.tr(),
    onTap: onFetch,
    child: ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.only(bottom: 70),
      itemCount: list.length,
      separatorBuilder: (context, index) => 10.hBox,
      itemBuilder: (context, index) {
        return BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
          bloc: di<FetchUserDataBloc>(),
          builder: (context, state) {
            return MultiTapCard(
              onTap: () {
                if (state.reqState == RequestState.loaded) {
                  Methods().checkIfRoomHasPassword(
                    context: context,
                    isFomHome: true,
                    roomData: list[index],
                  );
                }
              },
              child: CardLiveWidget(roomEntity: list[index]),
            );
          },
        );
      },
    ),
  );
}

class _MeTabBarBody extends StatelessWidget {
  const _MeTabBarBody({required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Padding(
        padding: context.paddingSymmetric(horizontal: 15),
        child: TabBar(
          controller: controller,
          dividerHeight: 0.0,
          physics: const AlwaysScrollableScrollPhysics(),
          indicator: MDIndicator(
            indicatorColor: ColorManager.lightBlack,
            indicatorWidth: 17.w,
            indicatorHeight: 4.h,
            radius: 20,
          ),
          indicatorPadding:
              EdgeInsets.symmetric(vertical: -2.5.h, horizontal: 20.w),
          unselectedLabelStyle: context.bodyLarge.w500
              .colorExt(ColorManager.blackColor.withValues(alpha: (0.6))),
          labelStyle: context.bodyLarge.bold.colorExt(ColorManager.blackColor),
          labelPadding: context.paddingZero(),
          tabs: [
            Text(StringManager.friends.tr()),
            Text(StringManager.following.tr()),
            Text(StringManager.createRoom.tr()),
          ],
        ),
      ),
    );
  }
}
