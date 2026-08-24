import 'package:general/src/core/index.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/bloc/bloc_user_badges/get_user_badges_state.dart';

class BadgesWidget extends StatelessWidget {
  const BadgesWidget({super.key, required this.getUserBadgesBloc});

  final GetUserBadgesBloc getUserBadgesBloc;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetUserBadgesBloc, GetUserBadgesState>(
      bloc: getUserBadgesBloc,
      builder: (context, state) {
        final data = state.userBadge?.regular ?? [];
        return HandlingDataWidget(
          reqState: state.userStates,
          title: StringManager.noDataYet.tr(),
          subTitle: StringManager.pleaseTryAgine.tr(),
          child: Column(
            children: [
              Row(
                children: [
                  TextWidget(
                    StringManager.title.tr(),
                    style: context.bodyMedium
                        .size(16)
                        .colorExt(ColorManager.blackColor),
                  ),
                  TextWidget(
                    " (${state.userBadge?.regular.length.toString()})",
                    style: context.bodyMedium
                        .size(14)
                        .colorExt(ColorManager.trailingColor),
                  ),
                ],
              ),
              5.hBox,
              SizedBox(
                width: ScreenUtil().screenWidth,
                child: Wrap(
                  spacing: 3.w,
                  runSpacing: 3.h,
                  children: data.map((badge) {
                    return badge.imageType == "svga"
                        ? CacheSvgaWidget(
                            url: EndPoints.getImage(badge.image),
                            boxFit: BoxFit.fill,
                            height: 30.h,
                            width: 90.h,
                          )
                        : ImageViewWidget(
                            height: 30.h,
                            width: 90.h,
                            url: badge.image,
                            boxFit: BoxFit.fill,
                          );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
