import 'package:general/county_code/country_picker.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';

part 'components/form_auth_body.dart';

part 'components/third_party_body.dart';

class RegisterPage extends StatelessWidget {
  final String countryName;
  final String countryCode;
  final TextEditingController phoneNumber;

  const RegisterPage(
      {super.key,
      required this.countryName,
      required this.countryCode,
      required this.phoneNumber});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        bool exit = await showExitDialog(context, false);
        if (exit) {
          Navigator.of(context).pop();
          // di<OtpBloc>().state.timer?.cancel();
          context.read<OtpBloc>().resetTimerCounter();

// Exit the page if user confirms
        } // If true, exit the page; if false, stay on the page.
      },
      child: Scaffold(
        backgroundColor: ColorManager.white,
        appBar: AppBarWidget(
          onLeadingPressed: () async {
            bool exit = await showExitDialog(context, false);
            if (exit) {
              Navigator.pop(context);
              // di<OtpBloc>().state.timer?.cancel();
              context.read<OtpBloc>().resetTimerCounter();
            }
          },
          title: StringManager.registration.tr(),
          backgroundColor: ColorManager.white,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: context.paddingOnly(start: 15, end: 15),
            child: _FormAuthBody(
              countryName: countryName,
              countryCode: countryCode,
              phoneNumberText: phoneNumber,
            ),
          ),
        ),
      ),
    );
  }
}

Future<bool> showExitDialog(BuildContext context, bool? isResatPass) async {
  return await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
          title: TextWidget(
            isResatPass ?? false
                ? StringManager.exitDialogForgetPass.tr()
                : StringManager.exitDialogTitle.tr(),
            style: context.bodyMedium
                .size(15)
                .colorExt(ColorManager.blackColor)
                .w500,
          ),
          actions: [
            ButtonWidget(
                backgroundColor: ColorManager.primary,
                title: TextWidget(
                  StringManager.thinkAgain.tr(),
                  style: context.bodyMedium.colorExt(ColorManager.whiteColor),
                ),
                onPressed: () => Navigator.of(context).pop(false)),
            20.hBox,
            ButtonWidget(
                backgroundColor: ColorManager.white,
                borderColor: ColorManager.primary,
                title: TextWidget(
                  isResatPass ?? false?
                  StringManager.giveUpResat:
                  StringManager.giveUpRegistering.tr(),
                  style: context.bodyMedium.colorExt(ColorManager.primary),
                ),
                onPressed: () {
                  isResatPass ?? false? null:Navigator.of(context).pop(true);

                  Navigator.of(context).pop(true);
                }),
          ],
        ),
      ) ??
      false; // Default to false if dialog is dismissed
}
