import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';

import 'package:general/src/features/profile/presentation/profile/view/page/edit_info_screen/bloc/edit_information/edit_information_bloc.dart';

class CountryPickerWidget extends StatelessWidget {
  const CountryPickerWidget({
    super.key,
    required this.controller,
    this.isDefault = true,
    this.title,
  });

  final TextEditingController controller;
  final String? title;
  final bool isDefault;

  @override
  Widget build(BuildContext context) {
    if (di<CountriesBloc>().state.requestState != RequestState.loaded) {
      di<CountriesBloc>().add(const FetchCountriesEvent());
    }
    return BlocBuilder<CountriesBloc, CountriesState>(
      bloc: di<CountriesBloc>(),
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: TextInputWidget(
            isDefault
                ? StringManager.yourCountry.tr()
                : state.controllerEditInfo.text.isEmpty
                    ? di<EditInformationBloc>().state.country.text
                    : state.controllerEditInfo.text,
            controller: isDefault ? state.controller : state.controllerEditInfo,
            title: title,
            textColor: ColorManager.blackColor.withValues(alpha: 0.45),
            textStyle: context.bodyMedium.colorExt(ColorManager.blackColor..withValues(alpha: 0.45)),
            hintStyle: context.bodyMedium.colorExt(ColorManager.blackColor..withValues(alpha: 0.45)),
            suffixColor: ColorManager.primary,
            prefixIcon: Image.asset("AssetsManager.country",scale: 3,),
            suffixIcon:const Icon(Icons.keyboard_arrow_down_outlined,size: 25,color: ColorManager.appBarTitlegrey,),
            prefixColor: ColorManager.primary,
            readOnly: true,
            contentPadding: context.paddingAll(15),
            onTap: isDefault
                ? () {
                    state.countryEntity == null
                        ? di<CountriesBloc>().add(
                            SelectedCountryEvent(
                              countryId: '',
                              countryEntity: state.countries[0],
                            ),
                          )
                        : null;
                    Methods.showCupertinoCountriesPicker(
                      context: context,
                      isFirstOpen: controller.text.isNotEmpty,
                      onChanged: (_) {
                        di<CountriesBloc>().add(
                          SelectedCountryEvent(
                            countryId: '',
                            countryEntity: state.countries[_],
                          ),
                        );
                        Methods.printLog(
                            "select_country =====> ${state.countries[_]}");
                      },
                      children:
                          List.generate(state.countries.length, (_) {
                        return Text(
                          state.countries[_].name ?? "",
                          style: context.bodyLarge,
                        );
                      }),
                    );
                  }
                : () {
                    state.countryEntityEditInfo == null
                        ? di<CountriesBloc>().add(
                            SelectedEditInfoCountryEvent(
                              countryEntityEditInfo: state.countries[0],
                            ),
                          )
                        : null;
                    Methods.showCupertinoCountriesPicker(
                      context: context,
                      isFirstOpen: controller.text.isNotEmpty,
                      onChanged: (_) {
                        di<CountriesBloc>().add(
                          SelectedEditInfoCountryEvent(
                            countryEntityEditInfo: state.countries[_],
                          ),
                        );
                      },
                      children: List.generate(
                        state.countries.length,
                        (_) {
                          return Text(
                            state.countries[_].name ?? "",
                            style: context.bodyLarge,
                          );
                        },
                      ),
                    );
                  },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return StringManager.requiredField.tr();
              }
              return null;
            },
            fillColor: ColorManager.white,
          ),
        );
      },
    );
  }
}
