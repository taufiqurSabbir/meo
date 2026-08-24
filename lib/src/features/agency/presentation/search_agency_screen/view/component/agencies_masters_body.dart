part of 'package:general/src/features/agency/presentation/search_agency_screen/view/search_for_agency_screen.dart';

class _AgenciesMastersBody extends StatelessWidget {
  const _AgenciesMastersBody({required this.selectedIdNotifier});

  final ValueNotifier<String> selectedIdNotifier;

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
                itemCount: state.agencySearchModel?.agencyMasters?.length ?? 0,
                itemBuilder: (context, index) {
                  return ValueListenableBuilder(
                    valueListenable: selectedIdNotifier,
                    builder: (context, _, child) => SearchItemWidget(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (context) {
                            return ShowHostsAgency(
                              isProfile: false,
                              agencyData: AgenciesEntity(
                                image: state.agencySearchModel
                                    ?.agencyMasters?[index].agency?.image ??
                                    "",
                                id: state.agencySearchModel?.agencyMasters?[index]
                                    .agency?.id ??
                                    0,
                                name: state.agencySearchModel
                                    ?.agencyMasters?[index].agency?.name ??
                                    "",
                                members: state.agencySearchModel
                                    ?.agencyMasters?[index].agency?.members ??
                                    [],
                              ),
                            );
                          },
                        ));
                      },
                      ownerImage:
                      state.agencySearchModel!.agencyMasters![index].image ??
                          "",
                      ownerId: state.agencySearchModel!.agencyMasters![index].id
                          .toString() ??
                          "",
                      isSelected: selectedIdNotifier.value ==
                          '${state.agencySearchModel!.agencyMasters![index].id}',
                      id: '${state.agencySearchModel!.agencyMasters![index].uuid}',
                      name:
                      '${state.agencySearchModel!.agencyMasters![index].name}',
                      image:
                      '${state.agencySearchModel!.agencyMasters![index].image}',
                      usersNumber:
                      '${state.agencySearchModel!.agencyMasters![index].totalMember}', bio: '',
                    ),
                  );
                },
              ));
          },
        );
    }
}
