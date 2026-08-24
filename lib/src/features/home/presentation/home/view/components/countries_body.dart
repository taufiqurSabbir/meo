part of 'package:general/src/features/home/presentation/home/view/home_page.dart';

class CountriesBody extends StatefulWidget {
  final bool? isFromExplore;

  const CountriesBody({
    super.key,
    this.isFromExplore = false,
  });

  @override
  State<CountriesBody> createState() => CountriesBodyState();
}

class CountriesBodyState extends State<CountriesBody> {
  @override
  Widget build(BuildContext context) {
    final bloc = di<CountriesBloc>();
    return BlocBuilder<CountriesBloc, CountriesState>(
      bloc: bloc,
      builder: (context, state) {
        return Padding(
          padding: context.paddingSymmetric(horizontal: 10),
          child: HandlingDataWidget(
            reqState: state.requestState,
            title: StringManager.noCountries.tr(),
            subTitle: StringManager.noCountriesMsg.tr(),
            onTap: () => bloc.add(const FetchCountriesEvent()),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 340.w,
                  height: 40.h,
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: context.paddingZero(),
                    scrollDirection: Axis.horizontal,
                    itemCount: state.countries.length,
                    itemBuilder: (context, index) {
                      int countryIndex = index;
                      return CountryWidget(
                        countryEntity: state.countries[countryIndex],
                        onTap: () {
                          final country = state.countries[countryIndex];
                          final countryName = country.name ?? '';
                          final countryId = country.id;

                          // Get a stable root navigator context
                          final navContext =
                              Navigator.of(context, rootNavigator: true)
                                  .context;

                          // Pop current dialog safely
                          // context.popRoute();

                          Future.delayed(
                            const Duration(milliseconds: 120),
                            () {
                              // Open Country Options dialog on the root level
                              bottomDailog(
                                context: navContext,
                                widget: CountryOptionsDialog(
                                  countryName: countryName,
                                  onEnteringCountry: () {
                                    Future.delayed(
                                      const Duration(milliseconds: 100),
                                      () {
                                        bottomDailog(
                                          context: navContext,
                                          widget: FilterRoomPage(
                                            param: FilterRoomsParam(
                                              countryId: countryId,
                                              title: countryName,
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  onViewingCountry: () {
                                    di<CountriesBloc>().add(
                                      FetchCountryLink(
                                        country.id ?? -1,
                                        navContext,
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          );
                        },
                        isSelected: state.countryEntity?.id ==
                                state.countries[countryIndex].id &&
                            state.countryId != '',
                      );
                    },
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 40.h,
                  child: GestureDetector(
                    onTap: () {
                      bottomDailog(
                        context: context,
                        widget: const CountriesDialog(),
                      );
                    },
                    child: Container(
                      margin: context.paddingOnly(end: 3.0),
                      padding: context.paddingAll(4.0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ColorManager.primary,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: ColorManager.white,
                          size: 12.h,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
