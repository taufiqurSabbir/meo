import 'package:carousel_slider/carousel_slider.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/home/presentation/home/bloc/fetch_top_ranking_manager/fetch_top_ranking_bloc.dart';
import 'package:general/src/features/home/presentation/home/view/widgets/rank_widget.dart';


class SRRCarouselWidget extends StatefulWidget {
  const SRRCarouselWidget({super.key});

  @override
  State<SRRCarouselWidget> createState() => _SRRCarouselWidgetState();
}

class _SRRCarouselWidgetState extends State<SRRCarouselWidget> {

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FetchTopUserImageBloc, FetchTopRankingState>(
      bloc: di<FetchTopUserImageBloc>(),
      builder: (context, state) {
        if (state.requestState == RequestState.loading) {
          return const LoadingWidget();
        }
        return CarouselSlider(
          items: [
            RankSliderWidget(
              viewIndex: 2,
              data: state.rankingEntity?.receiver ?? [],
              background: AssetsManager.backgroundRankHomeCharm,
              color: ColorManager.receiverColors,
              title: StringManager.charmStar.tr(),
            ),
            RankSliderWidget(
              viewIndex: 1,
              data: state.rankingEntity?.sender ?? [],
              background: AssetsManager.backgroundRankHomeWealth,
              color: ColorManager.senderColors,
              title: StringManager.wealthStar.tr(),
            ),
            RankSliderWidget(
              viewIndex: 0,
              data: state.rankingEntity?.room ?? [],
              background: AssetsManager.backgroundRankHomeRoom,
              color: ColorManager.roomColors,
              title: StringManager.roomStar.tr(),
            ),

            RankSliderWidget(
              viewIndex: 3,
              data: state.rankingEntity?.topGamers.map((e) => e.image).toList() ?? [],
              background: AssetsManager.backgroundRankHomeGame,
              color: ColorManager.roomColors,
              title: StringManager.gameStar.tr(),
            ),
            // CpRankSliderWidget(
            //   viewIndex: 5,
            //   img1: (state.rankingEntity?.topCpEntity ?? []).isNotEmpty
            //       ? state.rankingEntity?.topCpEntity[0].userOne?.image ??
            //           ''
            //       : 'null',
            //   img2: (state.rankingEntity?.topCpEntity ?? []).isNotEmpty
            //       ? state.rankingEntity?.topCpEntity[0].userTwo?.image ??
            //           ''
            //       : 'null',
            //   icon: AssetsManager.heartCp,
            //   color: ColorManager.cpCouple,
            //   title: StringManager.couple.tr(),
            // ),
            // CpRankSliderWidget(
            //   viewIndex: 4,
            //   img1: (state.rankingEntity?.topCpEntity ?? []).length > 1
            //       ? state.rankingEntity?.topCpEntity[1].userOne?.image ??
            //           ''
            //       : 'null',
            //   img2: (state.rankingEntity?.topCpEntity ?? []).length > 1
            //       ? state.rankingEntity?.topCpEntity[1].userTwo?.image ??
            //           ''
            //       : 'null',
            //   icon: AssetsManager.brother,
            //   color: ColorManager.cpBro,
            //   title: StringManager.brother.tr(),
            // ),
            // CpRankSliderWidget(
            //   viewIndex: 3,
            //   img1: (state.rankingEntity?.topCpEntity ?? []).length > 2
            //       ? state.rankingEntity?.topCpEntity[2].userOne?.image ??
            //           ''
            //       : 'null',
            //   img2: (state.rankingEntity?.topCpEntity ?? []).length > 2
            //       ? state.rankingEntity?.topCpEntity[2].userTwo?.image ??
            //           ''
            //       : 'null',
            //   icon: AssetsManager.friendsCp,
            //   color: ColorManager.cpFriends,
            //   title: StringManager.friends.tr(),
            // ),
          ],
          options: CarouselOptions(
            initialPage: 0,
            reverse: false,
            autoPlay: true,
            aspectRatio: 5,
            viewportFraction: 0.53,
            enlargeFactor: 0.2,
            enableInfiniteScroll: true,
            height: 100.h,
            autoPlayInterval: const Duration(seconds: 5),
            autoPlayAnimationDuration: const Duration(milliseconds: 600),
            autoPlayCurve: Curves.easeInOutCubic,
            enlargeCenterPage: true,
            
            onPageChanged: (index, reason) {
              // di<GetCarouselBloc>()
              //     .add(ChangeCarsouleIndex(index: index));
            },
          ),
        );
      },
    );
  }
}