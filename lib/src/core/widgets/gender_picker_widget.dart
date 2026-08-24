import 'package:general/src/core/index.dart';

class GenderPickerWidget extends StatelessWidget {
  const GenderPickerWidget({
    super.key,
    required this.controller,
    this.title,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String? title;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextInputWidget(
      StringManager.gender.tr(),
      controller: controller,
      title: title,
      textColor: ColorManager.blackColor.withValues(alpha:0.45),
      textStyle: context.bodyMedium.colorExt(ColorManager.blackColor.withValues(alpha: 0.45) ),
      hintStyle: context.bodyMedium.colorExt(ColorManager.blackColor.withValues(alpha: 0.45)),
      suffixColor: ColorManager.primary,
      prefixIcon: Image.asset("AssetsManager.userSearch",scale: 3,),
      suffixIcon:const Icon(Icons.keyboard_arrow_down_outlined,size: 25,color: ColorManager.appBarTitlegrey,),
      prefixColor: ColorManager.primary,
      readOnly: true,
      onTap: () {
        Methods.showCupertinoGenderPicker(
          context: context,
          onChanged: onChanged,
        );
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return StringManager.requiredField.tr();
        }
        return null;
      },
    );
  }
}
