part of"package:general/src/features/agency/presentation/host_agency/view/component/agency_member_screen/agency_member_screen.dart";

class _HeaderBody extends StatelessWidget {
  const _HeaderBody({
    required this.state,
  });

  final ShowAgencyState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: context.paddingAll(10),
      // decoration: BoxDecoration(
      //   // color: ColorManager.white,
      //   borderRadius: 8.radius,
      //   boxShadow: [
      //     BoxShadow(
      //       color: Colors.black.withOpacity(0.8), // Shadow color
      //     ),
      //   ],
      // ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserImage(
                image: state.data?.image ?? '',
                borderRadius: 50.radius,
                imageSize: 65.w,
              ),
              15.wBox,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextWidget(
                    state.data?.name ?? '',
                    style: context.bodyMedium.w600.size(14),
                  ),
                  IdWithCopyIcon(
                    userId: state.data?.id.toString()??'',
                    needCopyIcon: false,
                    idStyle: context.bodyMedium.w500.size(10),
                    mainAxisAlignment: MainAxisAlignment.start,
                  ),
                ],
              ),
            ],
          ),
          10.hBox,
          Divider(
            endIndent: 20.w,
            indent: 20.w,
            color: Colors.black.withValues(alpha: (0.1 )),
          ),
          5.hBox,
          CustomRowWidget(
            title: StringManager.officeAdmin.tr(),
            iconName: AssetsManager.adminIcon,
            child: Row(
              children: [
                UserImage(
                  image: state.data?.owner?.profile?.image ?? '',
                  borderRadius: 50.radius,
                  imageSize: 30.w,
                ),
                5.wBox,
                TextWidget(
                  state.data?.owner?.name ?? '',
                  style: context.bodyLarge.w400.size(14),
                ),
              ],
            ),
            onTap: () {
              Methods().userProfileNavigator(
                context: context,
                userId: '${state.data?.owner?.id}',
              );
            },
          ),
          5.hBox,
          CustomRowWidget(
            title: StringManager.withdrawMySalary.tr(),
            iconName: AssetsManager.dollar1,
            scale: 25,
            child: BlocBuilder<MyStoreBloc, MyStoreState>(
              bloc: di<MyStoreBloc>(),
              builder: (context, state) {
                return TextWidget(
                  '${Methods().convertToAbbreviatedString(di<MyStoreBloc>().state.myStore!.userUsd)} \$',
                  style: context.bodyLarge.w400.size(14),
                );
              },
            ),
            onTap: () {
              Navigator.pushNamed(
                context,
                Routes.withDrawScreen,
                arguments: true,
              );
            },
          ),
        ],
      ),
    );

  }
}
