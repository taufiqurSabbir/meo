part of"package:general/src/features/agency/presentation/host_agency/view/component/agency_member_screen/agency_member_screen.dart";

class _WithdrawalBody extends StatelessWidget {
  const _WithdrawalBody({required this.bloc});

  final AgencyHostReportBloc bloc;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.paddingSymmetric(vertical: 10, horizontal: 15), //
      child: Container(
        padding: context.paddingSymmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: 12.radius,
        //  image: DecorationImage(
            // image: AssetImage(
            //   AssetsManager.agencyWithdrawelBackground,
            // ),
          //   fit: BoxFit.cover,
          // ),
        ),
        child: BlocBuilder<AgencyHostReportBloc, AgencyHostReportState>(
          bloc: bloc,
          builder: (context, state) {
            return HandlingDataWidget(
                reqState: state.requestState,
                title: StringManager.noAgencyDataNowTitle.tr(),
                subTitle: StringManager.noAgencyDataNowSubTitle.tr(),
                onTap: () {
                  di<AgencyHostReportBloc>().add(
                    AgencyHostReportEvent(
                        isFirsLoading: true,
                        mounth: '${DateTime.now().month}',
                        year: '${DateTime.now().year}'),
                  );
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextWidget(
                          Methods().convertToAbbreviatedString(state.data?.userSalary?.salary ?? 0),
                          style: context.bodyMedium.size(25).bold.colorExt(ColorManager.agencyYellow),

                        ),
                        TextWidget(
                          StringManager.usd.tr(),
                          style: context.bodyMedium.size(10).w700.colorExt(ColorManager.agencyYellow),


                        ),
                      ],
                    ),
                    TextWidget(
                      "-",
                      style: context.bodyMedium.size(10).bold.colorExt(ColorManager.agencyYellow),

                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextWidget(
                          Methods().convertToAbbreviatedString(state.data?.userSalary?.cutAmount ?? 0),
                          style: context.bodyMedium.size(25).bold.colorExt(ColorManager.agencyYellow),
                        ),
                        TextWidget(
                          StringManager.withdrawal.tr(),
                          style:  context.bodyMedium.size(10).w700.colorExt(ColorManager.agencyYellow),
                        ),
                      ],
                    ),
                    TextWidget(
                      "=",
                      style: context.bodyMedium.size(10).bold.colorExt(ColorManager.agencyYellow),


                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextWidget(
                          Methods().convertToAbbreviatedString(((state.data?.userSalary?.salary ?? 0) - (state.data?.userSalary?.cutAmount ?? 0))),
                          style: context.bodyMedium.size(25).bold.colorExt(ColorManager.agencyYellow),

                        ),
                        TextWidget(
                          StringManager.residual.tr(),
                          style: context.bodyMedium.size(10).w700.colorExt(ColorManager.agencyYellow),
                        ),
                      ],
                    ),
                  ],
                ));
          },
        ),
      ),
    );
  }
}
