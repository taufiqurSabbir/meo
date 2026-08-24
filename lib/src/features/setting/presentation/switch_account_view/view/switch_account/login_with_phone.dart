import 'package:general/county_code/country_picker.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/auth/presentation/intro/view/component/third_party_body_intro.dart';

import '../../../../../../core/index.dart';

class LoginWithPhoneScreen extends StatelessWidget {
  const LoginWithPhoneScreen({super.key, required this.login});
  final bool login;
  void _openCountryPicker(BuildContext context) {
    showCountryPicker(
      context: context,
      showSearch: true,
      countryListTheme: const CountryListThemeData(
          borderRadius: BorderRadius.zero,
          flagSize: 0,
          padding: EdgeInsets.only(top: 30)),
      showPhoneCode: true,
      onSelect: (Country country) {
        context.read<LoginBloc>().add(ChangeCountryEvent(country));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        return SizedBox(
          height: MediaQuery.of(context).size.height / 1,
          width: MediaQuery.of(context).size.width,
          child: Scaffold(
            backgroundColor: ColorManager.whiteColor,
            appBar: const AppBarWidget(
              backgroundColor: ColorManager.transparent,
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding:
                    context.paddingSymmetric(horizontal: 25.w, vertical: 0.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    10.hBox,
                    Image.asset(
                      scale: 7,
                      fit: BoxFit.contain,
                      AssetsManager.logo,
                    ),
                    10.hBox,
                    TextWidget(
                      StringManager.hiTemp.tr(),
                      style: context.bodyLarge.size(24).bold,
                    ),
                    const SizedBox(height: 5),
                    TextWidget(
                      StringManager.loginTel.tr(),
                      style: context.bodyMedium
                          .size(16)
                          .colorExt(ColorManager.blackColor),
                    ),
                    40.hBox,
                    GestureDetector(
                      onTap: () => _openCountryPicker(context),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border(
                              bottom: BorderSide(
                                  color: Colors.grey.withValues(alpha: 0.2))),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                TextWidget(
                                  StringManager.codeCountry.tr(),
                                  style: context.bodyLarge.size(13).colorExt(
                                      ColorManager.blackColor
                                          .withValues(alpha: 0.3)),
                                ),
                                TextWidget(
                                  " * ",
                                  style: context.bodyLarge
                                      .size(10)
                                      .colorExt(ColorManager.blodColor),
                                ),
                              ],
                            ),
                            5.hBox,
                            Row(
                              children: [
                                state.selectedCountry != null
                                    ? TextWidget(
                                        " ${state.selectedCountry?.name}   (+${state.selectedCountry?.phoneCode})",
                                        style: context.bodyMedium.size(16),
                                      )
                                    : TextWidget(
                                        " ${StringManager.pleaseInputCountryName.tr()}",
                                  style: context.bodyLarge
                                      .size(16)
                                      .copyWith(
                                      color: ColorManager.blackColor
                                          .withValues(alpha: 0.45)),
                                      ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    30.hBox,
                    TextInputWidget(
                      StringManager.phone.tr(),
                      label: TextWidget(
                        StringManager.phone.tr(),
                        style: context.bodyLarge.colorExt(
                          ColorManager.blackColor.withValues(alpha: 0.45),
                        ),
                      ),
                      contentPadding: EdgeInsets.zero,
                      keyboardType: TextInputType.phone,
                      onChanged: (value) {
                        context
                            .read<LoginBloc>()
                            .add(const UpdateFormValidationEvent());
                      },
                      border: UnderlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.grey.withValues(alpha: 0.2)),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.grey.withValues(alpha: (0.2))),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      errorBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.red),
                      ),
                      controller: state.phoneControllerNew,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return StringManager.requiredField.tr();
                        }
                        if (!Methods().isValidPhoneNumber(
                            state.selectedCountry?.countryCode ?? "SA",
                            value)) {
                          return StringManager.phoneValidator.tr();
                        }
                        return null;
                      },
                    ),
                    20.hBox,
                    TextInputWidget(
                      title: StringManager.password.tr(),
                      border: UnderlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.grey.withValues(alpha: (0.2))),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.grey.withValues(alpha: (0.2))),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      StringManager.password.tr(),
                      controller: state.passwordController,
                      suffixIcon: state.suffixIcon,
                      isPassword: state.isPassword,
                      contentPadding: EdgeInsets.zero,
                      suffixColor: Colors.grey,
                      suffixIconConstraints: BoxConstraints(
                        minWidth: 15.w,
                        minHeight: 15.h,
                        maxWidth: 15.w,maxHeight: 15.h
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return StringManager.requiredField.tr();
                        }
                        return null;
                      },
                      onChanged: (value) {
                        context
                            .read<LoginBloc>()
                            .add(const UpdateFormValidationEvent());
                      },
                      onPressed: () => context
                          .read<LoginBloc>()
                          .add(const TogglePasswordEvent()),
                    ),
                    40.hBox,
                    Center(
                      child: AbsorbPointer(
                        absorbing: state.isFormValid == true ? false : true,
                        child: ButtonWidget(
                            title: StringManager.login.tr(),
                            height: 50.h,
                            width: 200.w,
                            padding: EdgeInsets.zero,
                            paddingButton: EdgeInsets.zero,
                            radius: 30.r,
                            backgroundColor: state.isFormValid ?? false
                                ? ColorManager.primary
                                : Colors.grey.shade400,
                            isLoading: state.requestState.isLoading,
                            onPressed: () => context.read<LoginBloc>().add(
                                LoginWithPhoneEvent(
                                    context: context, isLogin: login))),
                      ),
                    ),
                    80.hBox,
                    const ThirdPartyBodyIntro(
                      isAddAccount: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
