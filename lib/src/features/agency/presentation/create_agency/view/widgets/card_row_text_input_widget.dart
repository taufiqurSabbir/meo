part of 'package:general/src/features/agency/presentation/create_agency/view/create_agency_screen.dart';

class _CardRowTextInputWidget extends StatelessWidget {
  const _CardRowTextInputWidget({
    required this.controller,
    required this.title,
    this.inputType,
    this.name,
  });

  final String title;
  final String? name;
  final TextEditingController controller;
  final TextInputType? inputType;

  @override
  Widget build(BuildContext context) {
    return TextInputWidget(
      StringManager.enter.tr(),
      title: title.tr(),
      controller: controller,
      // hintTextDirection: Methods().isLanguageArabic
      //     ? TextDirection.ltr
      //     : TextDirection.rtl,
      contentPadding: context.paddingSymmetric(
        vertical: 20.w,
        horizontal: 15.w,
      ),
      fillColor: ColorManager.veryLightBlack,
    );
  }
}
