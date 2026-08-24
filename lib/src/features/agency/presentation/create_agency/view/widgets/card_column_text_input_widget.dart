part of 'package:general/src/features/agency/presentation/create_agency/view/create_agency_screen.dart';

class _CardColumnTextInputWidget extends StatelessWidget {
  const _CardColumnTextInputWidget({
    required this.controller,
    required this.title,
    this.inputType,
    this.child = const SizedBox.shrink(),
    this.onChanged,
    this.onTap,
  });

  final String title;
  final TextEditingController controller;
  final TextInputType? inputType;
  final Widget child;
  final Function(String?)? onChanged;
 final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ScreenUtil().screenWidth,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextInputWidget(
            StringManager.enter.tr(),
            title: title.tr(),
            controller: controller,
            fillColor: ColorManager.veryLightBlack,
            contentPadding: context.paddingSymmetric(
              vertical: 20,
              horizontal: 18,
            ),
            onChanged: onChanged,
            onTap: onTap,
          ),
          child,
        ],
      ),
    );
  }
}
