import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/presentation/terms_and_condition/bloc/privacy_policy_bloc.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

class PrivacyPolicyPage extends StatefulWidget {
  const PrivacyPolicyPage({super.key});

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  @override
  void initState() {
    if(!di<PrivacyPolicyBloc>().state.requestState.isLoaded) {
      di<PrivacyPolicyBloc>().add(PrivacyPolicyEvent());
    }
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.offWhite,
      appBar:  AppBarWidget(
        backgroundColor: ColorManager.offWhite,

        title: StringManager.privacyPolicy.tr(),
      ),
      body: Container(
        width: ScreenUtil().screenWidth,
        height: ScreenUtil().screenHeight,
        decoration: const BoxDecoration(),
        padding: context.paddingSymmetric(horizontal: 20),
        child: BlocBuilder<PrivacyPolicyBloc, PrivacyPolicyState>(
          bloc: di<PrivacyPolicyBloc>(),
          builder: (context, state) {
            return HandlingDataWidget(
                reqState: state.requestState,
                title: StringManager.noDataYet.tr(),
                subTitle: StringManager.tryAgain.tr(),
              onTap: (){
    
              },
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      5.hBox,
                      HtmlWidget(
                        HiveManager().getData(KeysManager.USER_BOX, KeysManager.LANG_CODE_KEY)== 'ar' ?
                        state.messagePrivacy?.html?.content.toString()??'':  state.messagePrivacy?.html?.contentEn.toString()??'',
                        textStyle: context.bodyLarge.colorExt(ColorManager.blackColor),
                      ),
                      5.hBox,
                    ],
                  ),
                ),
            );
          },
        ),
      ),
    );
  }
}