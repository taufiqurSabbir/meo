import 'package:general/src/core/index.dart';
import 'package:general/src/features/profile/presentation/medals/bloc/badge_bloc/badges_bloc.dart';

class CollectedAchievements extends StatelessWidget {
  const CollectedAchievements(
      {super.key, required this.userId, required this.getBadgesBloc});
  final String userId;
  final GetBadgesBloc getBadgesBloc;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetBadgesBloc, GetBadgesStates>(
      bloc: getBadgesBloc,
      builder: (context, state) {
        return HandlingDataWidget(
          reqState: state.myAllBadgeState,
          title: StringManager.noDataYet.tr(),
          subTitle: StringManager.pleaseTryAgine.tr(),
          onTap: () => di<GetBadgesBloc>().add(GetMyAllBadges(id: userId)),
          child: Column(
            children: [
              10.hBox,
              Row(
                children: [
                  TextWidget(
                    "${StringManager.badgeQuantity.tr()}: ",
                    style: context.bodyMedium
                        .size(12)
                        .colorExt(ColorManager.greyTextColor),
                  ),
                  TextWidget(
                    state.myAllBadge.length.toString(),
                    style: context.bodyMedium.bold
                        .size(13)
                        .colorExt(ColorManager.primary),
                  ),
                ],
              ),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.98,
                  ),
                  itemCount: state.myAllBadge.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: context.paddingSymmetric(horizontal: 0, vertical: 5),
                  itemBuilder: (__, index) {
                    return Container(
                      decoration: BoxDecoration(
                        color: ColorManager.white,
                        borderRadius: 8.radius,
                        border: Border.all(
                            width: 0.6,
                            color: ColorManager.grey.withValues(alpha: (0.1))),
                        boxShadow: [
                          BoxShadow(
                            color: ColorManager.grey.withValues(alpha: (0.0)),
                            blurRadius: 1,
                            spreadRadius: 1,
                            offset: const Offset(0, 0),
                          ),
                        ],
                      ),
                      padding: context.paddingAll(3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          state.myAllBadge[index].image.contains('.svga')
                              ? CacheSvgaWidget(
                                  url: EndPoints.getImage(
                                      state.myAllBadge[index].image),
                                  boxFit: BoxFit.fill,
                                  height: 60.h,
                                  width: 60.h,
                                )
                              : ImageViewWidget(
                                  boxFit: BoxFit.fill,
                                  height: 60.h,
                                  width: 60.h,
                                  url: state.myAllBadge[index].image,
                                ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
