import 'package:general/county_code/country_picker.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/register_dialog.dart';
import 'package:general/src/features/auth/auth.dart';
part 'components/form_auth_body.dart';

class LoginPage extends StatelessWidget {

  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:  const AppBarWidget(
        backgroundColor: ColorManager.offWhite,

      ),
      body: Padding(
        padding: context.paddingSymmetric(horizontal: 20),
        child:  const _FormAuthBody(),
      ),
    );
  }
}
