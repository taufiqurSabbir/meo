
import 'package:general/county_code/country_picker.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';

part 'components/recover_password_body.dart';

class RecoverPasswordPage extends StatelessWidget {
  const RecoverPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          bool exit = await showExitDialog(context,true);
          if (exit) {
            Navigator.of(context).pop(); // Exit the page if user confirms
          }
        },
      child: Scaffold(
        backgroundColor: ColorManager.white,
        appBar: AppBarWidget(
          onLeadingPressed: () async{
            bool exit = await showExitDialog(context,true);
            if (exit) {
              Navigator.pop(context);
              Navigator.pop(context);
            }
          },
          backgroundColor: ColorManager.white,
          title: TextWidget(
            StringManager.receiveCode.tr(),
            style: context.bodyLarge.bold.colorExt(ColorManager.textColorMain).copyWith(
              fontSize: 21.sp
            ),
          ),
        ),
        body: const SingleChildScrollView(
          child: _RecoverPasswordBody(),
        ),
      ),
    );
  }
}
