import 'package:general/src/features/setting/presentation/invitation/bloc/invite_bloc.dart';

import '../../../../../../core/index.dart';

class ProfitCard extends StatelessWidget {
  const ProfitCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(

      margin: EdgeInsets.symmetric(vertical: 10.h),
      padding: context.paddingSymmetric(vertical: 20.h),
      decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            ColorManager.mainColor,
            Colors.white.withValues(alpha: (0.8 )),
            Colors.white.withValues(alpha: (0.9 )),
            Colors.white,
          ], begin: Alignment.topLeft, end: Alignment.bottomRight,),

          //color: Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.white)),
      child: BlocBuilder<SendInviteBloc, SendInviteState>(

        bloc: di<SendInviteBloc>(),
        builder: (context, state) {
          return HandlingDataWidget(
              reqState: state.getMyEarnInviteRequest,
              title: '',
              subTitle: '',
              child: SizedBox(

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            TextWidget(
                              StringManager.dayEarned.tr(),
                              style: context.bodyMedium.size(16).colorExt(ColorManager.blackColor),
                            ),
                            TextWidget(
                              state.getMyEarnInviteSuccess?.dayEarned
                                      .toString() ??
                                  '',
                              style: context.bodyMedium.size(16).colorExt( ColorManager.blackColor).bold

                            ),
                          ],
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            TextWidget(StringManager.dayInvited.tr(),
                                style: context.bodyMedium.size(16).colorExt( ColorManager.blackColor)
                              ),
                            TextWidget(
                                state.getMyEarnInviteSuccess?.dayInvited
                                        .toString() ??
                                    '',
                                style:context.bodyMedium.size(16).colorExt( ColorManager.blackColor).bold),
                          ],
                        ),
                      ],
                    ),
                    10.hBox,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(StringManager.totalEarned.tr(),
                                style:context.bodyMedium.size(16).colorExt(ColorManager.blackColor)
              ),
                            Text(
                                state.getMyEarnInviteSuccess?.totalEarned
                                        .toString() ??
                                    '',
                                style: context.bodyMedium.size(16).bold.colorExt(ColorManager.blackColor,)
                               ),
                          ],
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(StringManager.totalInvited.tr(),
                                style:context.bodyMedium.size(16).colorExt(ColorManager.blackColor)
                            ),
                            Text(
                                state.getMyEarnInviteSuccess?.totalInvited
                                        .toString() ??
                                    '',
                                style: context.bodyMedium.size(16).bold.colorExt(ColorManager.blackColor)
                                ),
                          ],
                        ),
                      ],
                    ),
                    10.hBox,

                    ButtonWidget(
                       width: 200.w,
                    height: 50.h,
                      title: StringManager.watch.tr(),
                      backgroundColor: ColorManager.primary,
                      onPressed: () {
                           Navigator.pushNamed(
                        context,
                        Routes.inviteUser,
                      );
                      },
                    ),
                  ],
                ),
              ));
        },
      ),
    );
  }
}
