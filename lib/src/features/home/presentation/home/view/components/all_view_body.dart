part of 'package:general/src/features/home/presentation/home/view/home_page.dart';

class _AllViewBody extends StatefulWidget {
  const _AllViewBody({required this.bloc});

  final HomeBloc bloc;

  @override
  State<_AllViewBody> createState() => _AllViewBodyState();
}

class _AllViewBodyState extends State<_AllViewBody>
    with AutomaticKeepAliveClientMixin {
  ValueNotifier<double> isChange = ValueNotifier(0.0);

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicatorWidget(
      onRefresh: () async {
        di<CountriesBloc>().add(const FetchCountriesEvent(isLoading: false));
        di<GetCarouselBloc>()
            .add(const GetHomeTopCarouselEvent(isLoading: false));
        di<GetCarouselBloc>()
            .add(const GetHomeMiddleCarouselEvent(isLoading: false));
        di<CountriesBloc>().add(const UnSelectedCountryHotEvent());
        widget.bloc.add(
          const FetchPopularRoomsEvent(
            popularLoading: true,
            isFirstPage: true,
          ),
        );
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        controller: widget.bloc.state.popularScrollCtrl,
        slivers: [
          SliverToBoxAdapter(
            child: 3.hBox,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: context.paddingSymmetric(horizontal: 15),
              child: const CarouselWidget(
                type: "event",
                source: 'homeTop',
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: SRRCarouselWidget(),
          ),
          SliverToBoxAdapter(
            child: TopThreeRoomBody(
              rooms: widget.bloc.state.popular.length == 1
                  ? widget.bloc.state.popular
                  : widget.bloc.state.popular.length == 2
                      ? widget.bloc.state.popular
                      : widget.bloc.state.popular.take(3).toList(),
            ),
          ),
          if (Platform.isIOS) SliverToBoxAdapter(child: 10.hBox),
          SliverAppBar(
            toolbarHeight: 30.h,
            collapsedHeight: 35.h,
            expandedHeight: 30.h,
            backgroundColor: ColorManager.transparent,
            flexibleSpace: const FlexibleSpaceBar(
              background: CountriesBody(),
            ),
            pinned: false,
            floating: false,
            primary: false,
          ),
          SliverToBoxAdapter(
            child: 10.hBox,
          ),
          SliverToBoxAdapter(
            child: ListView.separated(
              padding: context.paddingOnly(bottom: 70),
              itemCount: () {
                final total = widget.bloc.state.popular.length;

                if (total == 0) return 1;
                if (total <= 3) return 1;
                return (total - 3) + 1;
              }(),
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              separatorBuilder: (context, index) => 10.hBox,
              itemBuilder: (context, index) {
                final popular = widget.bloc.state.popular;
                final total = popular.length;

                if (total == 0) {
                  return Padding(
                    padding: context.paddingSymmetric(horizontal: 15),
                    child: const CarouselWidget(
                      type: "noEvent",
                      source: 'homeMiddle',
                    ),
                  );
                }

                if (total <= 3) {
                  return Padding(
                    padding: context.paddingSymmetric(horizontal: 15),
                    child: const CarouselWidget(
                        type: "noEvent", source: 'homeMiddle'),
                  );
                }
                if (index == 1) {
                  return Padding(
                    padding: context.paddingSymmetric(horizontal: 15),
                    child: const CarouselWidget(
                        type: "noEvent", source: 'homeMiddle'),
                  );
                }
                final roomIndex =
                    total > 3 ? index - (index > 1 ? 1 : 0) + 3 : null;

                if (roomIndex != null && roomIndex < total) {
                  return BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
                    bloc: di<FetchUserDataBloc>(),
                    builder: (context, state) {
                      return MultiTapCard(
                        onTap: () {
                          if (state.reqState == RequestState.loaded) {
                            Methods().checkIfRoomHasPassword(
                              context: context,
                              isFomHome: true,
                              roomData: popular[roomIndex],
                            );
                          }
                        },
                        child: CardLiveWidget(
                          roomEntity: popular[roomIndex],
                          index: roomIndex,
                        ),
                      );
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
