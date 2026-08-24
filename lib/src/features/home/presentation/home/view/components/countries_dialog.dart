import 'package:general/src/features/auth/presentation/country/bloc/countries_bloc.dart';
import 'package:general/src/features/home/presentation/home/view/components/filter_room_page.dart';
import 'package:general/src/features/home/presentation/home/view/widgets/country_widget_item_dialog.dart';

import '../../../../../../core/index.dart';
import '../../../../../../core/widgets/bottom_dialog.dart';

class CountriesDialog extends StatefulWidget {
  const CountriesDialog({super.key});

  @override
  State<CountriesDialog> createState() => _CountriesDialogState();
}

class _CountriesDialogState extends State<CountriesDialog> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  bool isArabic(String text) {
    final arabicRegex = RegExp(r'[\u0600-\u06FF]');
    return arabicRegex.hasMatch(text);
  }

  @override
  void initState() {
    if (HiveManager()
                    .getData(KeysManager.USER_BOX, KeysManager.LANG_CODE_KEY) ==
                'ar' &&
            !isArabic(di<CountriesBloc>().state.countries.first.name ?? "") ||
        HiveManager()
                    .getData(KeysManager.USER_BOX, KeysManager.LANG_CODE_KEY) ==
                'en' &&
            isArabic(di<CountriesBloc>().state.countries.first.name ?? "")) {
      di<CountriesBloc>().add(const FetchCountriesEvent());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = di<CountriesBloc>();
    return Container(
      height: 310.h,
      width: ScreenUtil().screenWidth,
      decoration: BoxDecoration(
        color: ColorManager.white,
        borderRadius: BorderRadius.only(
          topLeft: 10.radiusCircular,
          topRight: 10.radiusCircular,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: context.paddingSymmetric(horizontal: 10, vertical: 15),
            child: TextWidget(
              StringManager.countries.tr(),
              style: context.bodyMedium.w600.colorExt(ColorManager.blackColor),
            ),
          ),
          BlocBuilder<CountriesBloc, CountriesState>(
            bloc: bloc,
            builder: (context, state) {
              return HandlingDataWidget(
                reqState: state.requestState,
                title: StringManager.noCountries.tr(),
                subTitle: StringManager.noCountriesMsg.tr(),
                onTap: () => bloc.add(const FetchCountriesEvent()),
                child: SizedBox(
                  height: 250.h,
                  child: GridView.builder(
                    shrinkWrap: true,
                    padding: context.paddingAll(10),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 3.40,
                      mainAxisSpacing: 10.w,
                      crossAxisSpacing: 10.w,
                    ),
                    itemCount: state.countries.length,
                    itemBuilder: (context, index) {
                      int countryIndex = index;
                      return CountryWidgetItemDialog(
                        countryEntity: state.countries[countryIndex],
                        onTap: () {
                          final country = state.countries[countryIndex];
                          final countryName = country.name ?? '';
                          final countryId = country.id;

                          final navContext =
                              Navigator.of(context, rootNavigator: true)
                                  .context;

                          context.popRoute();

                          bottomDailog(
                            context: navContext,
                            widget: CountryOptionsDialog(
                              countryName: countryName,
                              onEnteringCountry: () {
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
                              onViewingCountry: () {
                                di<CountriesBloc>().add(FetchCountryLink(
                                    country.id ?? -1, navContext));
                              },
                            ),
                          );
                        },
                        isSelected: state.countryEntity?.id ==
                                state.countries[countryIndex].id &&
                            state.countryId != '',
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class CountryOptionsDialog extends StatelessWidget {
  final String countryName;
  final VoidCallback onEnteringCountry;
  final VoidCallback onViewingCountry;

  const CountryOptionsDialog({
    super.key,
    required this.countryName,
    required this.onEnteringCountry,
    required this.onViewingCountry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ScreenUtil().screenWidth,
      padding: context.paddingOnly(bottom: 20, end: 20, start: 20, top: 10),
      decoration: BoxDecoration(
        color: ColorManager.white,
        borderRadius: BorderRadius.vertical(top: 10.radiusCircular),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            color: ColorManager.black,
            width: ScreenUtil().screenWidth * 0.1,
            height: 2.h,
          ),
          10.hBox,
          TextWidget(
            countryName,
            textAlign: TextAlign.center,
            style:
                context.bodyMedium.w600.size(16).colorExt(ColorManager.black),
          ),
          20.hBox,
          Row(
            children: [
              Expanded(
                child: ButtonWidget(
                  title: StringManager.viewCountry.tr(),
                  onPressed: () {
                    Navigator.of(context).pop();
                    onViewingCountry();
                  },
                  backgroundColor: ColorManager.transparent,
                  titleColor: ColorManager.primary,
                  borderColor: ColorManager.primary,
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                ),
              ),
              15.wBox,
              Expanded(
                child: ButtonWidget(
                  title: StringManager.enterCountry.tr(),
                  onPressed: () {
                    Navigator.of(context).pop();
                    onEnteringCountry();
                  },
                  backgroundColor: ColorManager.transparent,
                  titleColor: ColorManager.primary,
                  borderColor: ColorManager.primary,
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
