part of 'package:general/src/features/profile/presentation/profile/view/page/user_profile/user_profile.dart';

class SecondCardBody extends StatefulWidget {
  final UserEntity? data_;
  final bool isMyProfile;
  final FetchUserDataBloc fetchUserDataBloc;
  final GetUserBadgesBloc getUserBadgesBloc;

  const SecondCardBody(
      {super.key,
      this.data_,
      required this.isMyProfile,
      required this.getUserBadgesBloc,
      required this.fetchUserDataBloc});

  @override
  State<SecondCardBody> createState() => _SecondCardBodyState();
}

class _SecondCardBodyState extends State<SecondCardBody> {
  @override
  void initState() {
    super.initState();
    int length = 0;
    if (widget.data_?.myAgency != null) length++;
    if (widget.data_?.familyData != null) length++;
    if (widget.data_?.myShippingAgency != null) length++;

    di<FetchUserDataBloc>().add(UpdateLengthIndicatorEvent(length));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          5.hBox,
          FFLFBody(
            textColor: ColorManager.lightDarkText.withValues(alpha: 0.5),
            isMyProfile: widget.isMyProfile,
            dividerColor: ColorManager.lightDarkText,
            horizontalP: 0.w,
            verticalP: 0,
            data: widget.data_,
          ),
          20.hBox,
          TextWidget(
            widget.data_?.bio != null && widget.data_?.bio != ''
                ? widget.data_!.bio!
                : StringManager.bio.tr(),
            style: context.bodyMedium.w400
                .copyWith(color: ColorManager.textColor2Term, fontSize: 14),
          ),
          10.hBox,
          BadgesWidget(
            getUserBadgesBloc: widget.getUserBadgesBloc,
          ),
          widget.data_?.myAgency != null ? 20.hBox : 10.hBox,
          if (widget.data_?.myAgency != null ||
              widget.data_?.familyData != null ||
              widget.data_?.myShippingAgency != null)
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                CarouselSlider(
                  items: [
                    if (widget.data_?.myAgency != null)
                      FamilyAgencyGradientCard(
                        isAgency: true,
                        number:
                            widget.data_?.myAgency?.memberCount.toString() ??
                                '',
                        agencyID: widget.data_?.myAgency?.id.toString() ?? '',
                        topStars: widget.data_?.myAgency?.topStars ?? [],
                        backgroundImage: AssetsManager.agencyProfileBG,
                        onTap: () {
                          di<ShowAgencyBloc>().add(ShowAgencyEvent(
                              agencyId: widget.data_?.myAgency?.id,
                              isFirstLoading: true));
                          Navigator.push(context, MaterialPageRoute(
                            builder: (context) {
                              return const ShowHostsAgency(
                                agencyData: null,
                                isProfile: true,
                                // id: widget.data_?.myAgency?.id,
                              );
                            },
                          ));
                        },
                        image: widget.data_?.myAgency?.img ?? '',
                        title: widget.data_?.myAgency?.name ?? '',
                        endWidget: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: List.generate(
                              widget.data_?.myAgency?.topStars?.length ?? 0,
                              (index) => Padding(
                                padding: const EdgeInsets.only(left: 4.0),
                                child: UserImage(
                                  image: widget
                                          .data_?.myAgency?.topStars?[index] ??
                                      '',
                                  imageWidth: 30,
                                  imageHeight: 30,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (widget.data_?.myShippingAgency != null &&
                        ConstantsManager.isHostAgencyVisible)
                      FamilyAgencyGradientCard(
                        isAgency: true,
                        agencyID:
                            widget.data_?.myShippingAgency?.id.toString() ?? '',
                        onTap: () {
                          di<GetChargeAgencyBloc>().add(GetChargeAgencyEvent(
                              agencyId: widget.data_?.myShippingAgency?.id,
                              isFirstLoading: true));
                          Navigator.push(context, MaterialPageRoute(
                            builder: (context) {
                              return ShowShippingAgency(
                                agencyData: null,
                                isProfile: true,
                                id: widget.data_?.myShippingAgency?.id,
                              );
                            },
                          ));
                        },
                        backgroundImage: AssetsManager.shippingAgencyProfileBG,
                        image: widget.data_?.myShippingAgency?.img ?? '',
                        title: widget.data_?.myShippingAgency?.name ?? '',
                      ),
                    if (widget.data_?.familyData != null)
                      FamilyAgencyGradientCard(
                        onTap: () {
                          if (widget.data_?.familyData != null &&
                              widget.data_?.familyData!.ownerFamilyId != 0) {
                            Navigator.pushNamed(context, Routes.familyScreen,
                                arguments: '${widget.data_?.familyId}');
                          } else {
                            context.pushNamedRoute(Routes.familyRankPage);
                          }
                        },
                        backgroundImage: AssetsManager.familyProfileBG,
                        image: widget.data_?.familyData?.img ?? '',
                        title: widget.data_?.familyData?.name ?? '',
                        number:
                            widget.data_?.familyData?.memberNum.toString() ??
                                '',
                        agencyID: widget.data_?.familyData?.ownerFamilyId
                                .toString() ??
                            '',
                        endWidget: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: List.generate(
                              widget.data_?.familyData?.topStars?.length ?? 0,
                              (index) => Padding(
                                padding: const EdgeInsets.only(left: 4.0),
                                child: UserImage(
                                  image: widget.data_?.familyData
                                          ?.topStars?[index] ??
                                      '',
                                  imageWidth: 30,
                                  imageHeight: 30,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                  options: CarouselOptions(
                    initialPage: 0,
                    reverse: false,
                    autoPlay: true,
                    aspectRatio: 5,
                    viewportFraction: 0.8,
                    enlargeFactor: 0.2,
                    enableInfiniteScroll: true,
                    height: 100.h,
                    autoPlayInterval: const Duration(seconds: 5),
                    autoPlayAnimationDuration:
                        const Duration(milliseconds: 600),
                    autoPlayCurve: Curves.easeInOutCubic,
                    enlargeCenterPage: true,
                    onPageChanged: (index, reason) {
                      di<FetchUserDataBloc>()
                          .add(UpdateCurrentIndexEvent(index));
                    },
                  ),
                ),
                _buildIndicator(widget.fetchUserDataBloc.state),
              ],
            ),
          20.hBox,
        ],
      ),
    );
  }

  Widget _buildIndicator(FetchUserDataState state) {
    return BlocBuilder<FetchUserDataBloc, FetchUserDataState>(
      bloc: di<FetchUserDataBloc>(),
      builder: (context, state) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(state.lengthIndicator, (index) {
            return Container(
              width: 8.0,
              height: 8.0,
              margin:
                  const EdgeInsets.symmetric(vertical: 10.0, horizontal: 2.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: state.currentIndex == index
                    ? ColorManager.primary
                    : Colors.grey,
              ),
            );
          }),
        );
      },
    );
  }
}
