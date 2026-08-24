import 'package:general/src/core/index.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_intro_bloc/get_user_intro_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_intro_bloc/get_user_intro_state.dart';

import '../bloc/get_user_intro_bloc/get_user_intro_event.dart';

class CollectedRides extends StatelessWidget {
  const CollectedRides(
      {super.key, required this.userId, required this.getUserIntroBloc});
  final String userId;
  final GetUserIntroBloc getUserIntroBloc;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetUserIntroBloc, GetUserIntroState>(
      bloc: getUserIntroBloc,
      builder: (context, state) {
        return HandlingDataWidget(
          reqState: state.requestState,
          title: StringManager.noDataYet.tr(),
          subTitle: StringManager.pleaseTryAgine.tr(),
          onTap: () => di<GetUserIntroBloc>().add(GetUserIntro(id: userId)),
          child: Column(
            children: [
              10.hBox,
              Row(
                children: [
                  TextWidget(
                    "${StringManager.rideQuantity.tr()}: ",
                    style: context.bodyMedium
                        .size(12)
                        .colorExt(ColorManager.greyTextColor),
                  ),
                  TextWidget(
                    (state.userIntroModel?.length ?? 0).toString(),
                    style: context.bodyMedium.bold
                        .size(14)
                        .colorExt(ColorManager.primary),
                  ),
                ],
              ),
              GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1,
                ),
                itemCount: state.userIntroModel?.length ?? 0,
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
                    padding: context.paddingAll(5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        (state.userIntroModel?[index].image ?? '')
                                .contains('.svga')
                            ? CacheSvgaWidget(
                                url: EndPoints.getImage(
                                    state.userIntroModel?[index].image),
                                boxFit: BoxFit.fill,
                                height: 60.h,
                                width: 60.h,
                              )
                            : ImageViewWidget(
                                boxFit: BoxFit.fill,
                                height: 60.h,
                                width: 60.h,
                                url: state.userIntroModel?[index].image ?? '',
                              ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
