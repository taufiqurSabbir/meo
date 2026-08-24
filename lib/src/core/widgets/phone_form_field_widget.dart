import 'package:general/src/core/index.dart';

class PhoneFormFieldWidget extends StatelessWidget {
  final String hintText;
  final String? title;
  final Color? color;
  final PhoneController phoneController;
  final Function(PhoneNumber)? onChanged;

  const PhoneFormFieldWidget({
    super.key,
    required this.hintText,
    required this.phoneController,
    this.onChanged,
    this.title,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: PhoneFormField(
        onChanged: onChanged,
        style: context.bodyMedium.colorExt(ColorManager.blackColor),
        cursorColor: ColorManager.black,

        autofillHints: const [AutofillHints.telephoneNumber],
        decoration: InputDecoration(
          isDense: true,
          prefixIconColor: ColorManager.black,
          hintText: hintText,
          fillColor:  ColorManager.grayLight.withValues(alpha:0.8),
          hintStyle: context.bodyMedium.w400.colorExt(ColorManager.blackColor.withValues(alpha: 0.45)),

        ),
        countryButtonStyle: CountryButtonStyle(
          showFlag: false,
          showIsoCode: true,
          showDialCode: true,
          showDropdownIcon: true,
          padding: EdgeInsets.symmetric(horizontal: 15.w,vertical: 15.h),
        ),

        validator: PhoneValidator.compose(
          [
            PhoneValidator.required(
              context,
              errorText: 'Please enter a valid phone number'.tr(),
            ),
            PhoneValidator.validMobile(
              context,
              errorText: 'Please enter a valid phone number'.tr(),
            ),
          ],
        ),

        countrySelectorNavigator:
            CountrySelectorNavigator.draggableBottomSheet(

          titleStyle: context.bodyLarge.w600.colorExt(ColorManager.blackColor),
          subtitleStyle: context.bodyMedium.colorExt(ColorManager.greyTextColor),
          searchBoxTextStyle:
              context.bodyLarge.w600.colorExt(ColorManager.blackColor),
        ),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        controller: phoneController,
      ),
    );
  }

/*  PhoneNumberInputValidator? _getValidator(BuildContext context) {
    final List<PhoneNumberInputValidator> validators = [];
    validators.add(PhoneValidator.validMobile(context));
    return validators.isNotEmpty ? PhoneValidator.compose(validators) : null;
  } */
}
