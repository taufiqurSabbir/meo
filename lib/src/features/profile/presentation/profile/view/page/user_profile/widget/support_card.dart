import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_support/get_user_support_bloc.dart';
import 'package:general/src/features/profile/presentation/profile/view/page/user_profile/bloc/get_user_support/get_user_support_state.dart';

class SupportersCard extends StatelessWidget {
  final UserEntity? user;
  final GetSupporterBloc getSupporterBloc;

  const SupportersCard({
    super.key,
    required this.user,
    required this.getSupporterBloc,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetSupporterBloc, GetUserSupporterState>(
      bloc: getSupporterBloc,
      builder: (BuildContext context, GetUserSupporterState state) {
        return Column(
          children: [
            InkWell(
              onTap: () {
                Navigator.pushNamed(context, Routes.supportScreen,
                    arguments: SupportScreenParam(
                      userId: user?.id.toString() ?? '',
                      getSupporterBloc: getSupporterBloc,
                    ));
              },
              child: Padding(
                padding: context.paddingSymmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        TextWidget(
                          StringManager.supporters.tr(),
                          style: context.bodyMedium
                              .size(16)
                              .colorExt(ColorManager.blackColor),
                        ),
                        TextWidget(
                          " (${((state.topSupport?.topUser.length ?? 0) + (state.topSupport?.otherUsers.length ?? 0)).toString()})",
                          style: context.bodyMedium
                              .size(14)
                              .colorExt(ColorManager.trailingColor),
                        )
                      ],
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.trailingColor,
                      size: 14,
                    )
                  ],
                ),
              ),
            ),
            15.hBox,
            SizedBox(
              height: 160.h,
              width: double.infinity,
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        if (state.topSupport?.topUser[0].id != null ||
                            state.topSupport?.topUser[0].id != 0) {
                          Methods().userProfileNavigator(
                            context: context,
                            userId: '${state.topSupport?.topUser[0].id}',
                          );
                        } else {}
                      },
                      child: Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            image: DecorationImage(
                              fit: BoxFit.fill,
                              image: AssetImage(
                                AssetsManager.cpFrame1,
                              ),
                            )),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            (state.topSupport?.topUser.length ?? 0) > 0
                                ? ImageViewWidget(
                                    url: EndPoints.getImage(
                                        state.topSupport?.topUser[0].image),
                                    height: 60.h,
                                    width: 60.w,
                                    radius: 50.r,
                                    padding: EdgeInsetsDirectional.zero,
                                  )
                                : ImageWidget(
                                    height: 50,
                                    width: 50,
                                    image: AssetsManager.emptyUserRelation,
                                  ),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: 100.w,
                                minWidth: 1.w,
                              ),
                              child: TextWidget(
                                (state.topSupport?.topUser.length ?? 0) > 0
                                    ? state.topSupport?.topUser[0].name ?? ''
                                    : "",
                                overflow: TextOverflow.ellipsis,
                                style: context.bodyMedium
                                    .size(12)
                                    .colorExt(ColorManager.whiteColor),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                TextWidget(
                                  (state.topSupport?.topUser.length ?? 0) > 0
                                      ? state.topSupport?.topUser[0].total ??
                                          '0'
                                      : "",
                                  style: context.bodyLarge
                                      .size(11)
                                      .colorExt(ColorManager.whiteColor),
                                ),
                                if ((state.topSupport?.topUser.length ?? 0) >
                                    0) ...[
                                  5.wBox,
                                  ImageWidget(
                                      height: 10,
                                      width: 10,
                                      image: AssetsManager.coinIcon)
                                ]
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        if (state.topSupport?.topUser[1].id != null ||
                            state.topSupport?.topUser[1].id != 0) {
                          Methods().userProfileNavigator(
                            context: context,
                            userId: '${state.topSupport?.topUser[1].id}',
                          );
                        } else {}
                      },
                      child: Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            image: DecorationImage(
                              fit: BoxFit.fill,
                              image: AssetImage(
                                AssetsManager.cpFrame1,
                              ),
                            )),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            (state.topSupport?.topUser.length ?? 0) > 1
                                ? ImageViewWidget(
                                    url: state.topSupport?.topUser[1].image ??
                                        '',
                                    height: 60.h,
                                    width: 60.w,
                                    radius: 50.r,
                                    padding: EdgeInsetsDirectional.zero,
                                  )
                                : ImageWidget(
                                    height: 50,
                                    width: 50,
                                    image: AssetsManager.emptyUserRelation,
                                  ),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: 100.w,
                                minWidth: 1.w,
                              ),
                              child: TextWidget(
                                (state.topSupport?.topUser.length ?? 0) > 1
                                    ? state.topSupport?.topUser[1].name ?? ''
                                    : "",
                                overflow: TextOverflow.ellipsis,
                                style: context.bodyMedium
                                    .size(12)
                                    .colorExt(ColorManager.whiteColor),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                TextWidget(
                                  (state.topSupport?.topUser.length ?? 0) > 1
                                      ? state.topSupport?.topUser[1].total ??
                                          '0'
                                      : "",
                                  style: context.bodyLarge
                                      .size(11)
                                      .colorExt(ColorManager.whiteColor),
                                ),
                                if ((state.topSupport?.topUser.length ?? 0) >
                                    1) ...[
                                  5.wBox,
                                  ImageWidget(
                                      height: 10,
                                      width: 10,
                                      image: AssetsManager.coinIcon)
                                ]
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        if (state.topSupport?.topUser[2].id != null ||
                            state.topSupport?.topUser[2].id != 0) {
                          Methods().userProfileNavigator(
                            context: context,
                            userId: '${state.topSupport?.topUser[2].id}',
                          );
                        } else {}
                      },
                      child: Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            image: DecorationImage(
                              fit: BoxFit.fill,
                              image: AssetImage(
                                AssetsManager.cpFrame1,
                              ),
                            )),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            (state.topSupport?.topUser.length ?? 0) > 2
                                ? ImageViewWidget(
                                    url: EndPoints.getImage(
                                        state.topSupport?.topUser[2].image),
                                    height: 60.h,
                                    width: 60.w,
                                    radius: 50.r,
                                    padding: EdgeInsetsDirectional.zero,
                                  )
                                : ImageWidget(
                                    height: 50,
                                    width: 50,
                                    image: AssetsManager.emptyUserRelation,
                                  ),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: 100.w,
                                minWidth: 1.w,
                              ),
                              child: TextWidget(
                                (state.topSupport?.topUser.length ?? 0) > 2
                                    ? state.topSupport?.topUser[2].name ?? ''
                                    : "",
                                overflow: TextOverflow.ellipsis,
                                style: context.bodyMedium
                                    .size(12)
                                    .colorExt(ColorManager.whiteColor),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                TextWidget(
                                  (state.topSupport?.topUser.length ?? 0) > 2
                                      ? state.topSupport?.topUser[2].total ??
                                          '0'
                                      : "",
                                  style: context.bodyLarge
                                      .size(11)
                                      .colorExt(ColorManager.whiteColor),
                                ),
                                if ((state.topSupport?.topUser.length ?? 0) >
                                    2) ...[
                                  5.wBox,
                                  ImageWidget(
                                      height: 10,
                                      width: 10,
                                      image: AssetsManager.coinIcon)
                                ]
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
