part of 'package:general/src/features/agency/presentation/search_agency_screen/view/search_for_agency_screen.dart';

class _AgenciesBody extends StatelessWidget {
  const _AgenciesBody({required this.selectedIdNotifier, this.isMaster});

  final ValueNotifier<String> selectedIdNotifier;
  final bool? isMaster;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgencySearchBloc, AgencySearchState>(
        bloc: di<AgencySearchBloc>(),
        builder: (context, state) {

          return HandlingDataWidget(
            reqState: di<AgencySearchBloc>().state.state,
            title: StringManager.noAgencyDataNowTitle.tr(),
            subTitle: StringManager.noAgencyDataNowSubTitle.tr(),
            child: ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.agencySearchModel?.agencies?.length ?? 0,
              padding: context.paddingSymmetric(horizontal: 5),
              shrinkWrap: true,
              itemBuilder: (context, index) {
                return ValueListenableBuilder(
                  valueListenable: selectedIdNotifier,
                  builder: (context, value, child) => SearchItemWidget(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(
                        builder: (context) {
                          return ShowHostsAgency(
                            isProfile: false,
                            agencyData: state.agencySearchModel?.agencies![index],
                          );
                        },
                      ));
                    },
                    isMaster: isMaster,
                    ownerImage: state.agencySearchModel?.agencies![index].owner?.image ?? "",
                    ownerId: state.agencySearchModel?.agencies![index].owner?.id.toString() ?? "",
                    isSelected: selectedIdNotifier.value ==
                        '${state.agencySearchModel?.agencies![index].id}',
                    id: '${state.agencySearchModel?.agencies![index].id}',
                    name: '${state.agencySearchModel?.agencies![index].name}',
                    image: '${state.agencySearchModel?.agencies![index].image}',
                    usersNumber:
                    '${state.agencySearchModel?.agencies![index].totalMembers}',
                    bio:'${state.agencySearchModel?.agencies![index].bio}' ,
                  ),
                );
              },
            ),
          );
          },
        );
    }
}