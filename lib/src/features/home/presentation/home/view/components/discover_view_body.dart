part of 'package:general/src/features/home/presentation/home/view/home_page.dart';

class _DiscoverViewBody extends StatefulWidget {
  const _DiscoverViewBody({required this.bloc});

  final HomeBloc bloc;

  @override
  State<_DiscoverViewBody> createState() => _DiscoverViewBodyState();
}

class _DiscoverViewBodyState extends State<_DiscoverViewBody> {
  @override
  void initState() {
    if (!widget.bloc.state.reqStateGlobal.isLoaded) {
      widget.bloc.add(const FetchGlobalRoomsEvent());
    }
    if (!di<GetCarouselBloc>().state.discoverState.isLoaded) {
      di<GetCarouselBloc>().add(const GetDiscoverCarouselEvent());
    }
    widget.bloc.add(const GlobalAddListenerEvent());
    super.initState();
  }

  @override
  void dispose() {
    widget.bloc.add(const GlobalRemoveListenerEvent());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicatorWidget(
      onRefresh: () async {
        di<GetCarouselBloc>()
            .add(const GetDiscoverCarouselEvent(isLoading: false));
        widget.bloc.add(const FetchGlobalRoomsEvent(
          globalLoading: false,
          isFirstPage: true,
        ));
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        controller: widget.bloc.state.globalScrollCtrl,
        slivers: [
          SliverToBoxAdapter(
            child: GestureDetector(
              onTap: () {
                context.pushNamedRoute(Routes.cpRank);
              },
              child: Container(
                height: 100.h,
                margin: context.paddingSymmetric(horizontal: 10),
                decoration: BoxDecoration(
                  borderRadius: 15.radius,
                  image: DecorationImage(
                    image: AssetImage(
                      AssetsManager.cpCardBackground,
                    ),
                    fit: BoxFit.fill,
                  ),
                ),
                child: Row(
                  children: [
                    10.wBox,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        15.hBox,
                        TextWidget(
                          StringManager.cpRank.tr(),
                          style: context.bodyLarge.w600
                              .colorExt(ColorManager.whiteColor),
                        ),
                        TextWidget(
                          StringManager.cpRankLastWeek.tr(),
                          style: context.bodyMedium
                              .colorExt(ColorManager.whiteColor)
                              .size(12),
                        ),
                      ],
                    ),
                    5.wBox,
                    SizedBox(
                      height: 80.h,
                      width: 170.h,
                      child: const RankDiscoverWidget(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // SliverToBoxAdapter(
          //   child: 5.hBox,
          // ),
          const SliverToBoxAdapter(
            child: FamilyCpCardBody(),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: context.paddingSymmetric(horizontal: 10, vertical: 5),
              child: const DiscoverCarouselList(),
            ),
          ),
        ],
      ),
    );
  }
}
