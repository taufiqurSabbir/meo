import 'package:general/src/core/widgets/bottom_dialog.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_bloc.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_event.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_state.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/view/switch_account/login_with_phone.dart';
import '../../../../../../core/index.dart';
import '../../../../../auth/auth.dart';
import '../../../settings_screen.dart';

class SwitchAccountScreen extends StatefulWidget {
  const SwitchAccountScreen({super.key});

  @override
  State<SwitchAccountScreen> createState() => _SwitchAccountScreenState();
}

class _SwitchAccountScreenState extends State<SwitchAccountScreen> {
  @override
  void initState() {
    if (!di<SwitchAccountBloc>().state.myAccountsRequest.isLoaded) {
      di<SwitchAccountBloc>().add(GetMyAccountsEvent());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height / 2,
      width: MediaQuery.of(context).size.width,
      child: BlocConsumer<SwitchAccountBloc, SwitchAccountState>(
        listener: (context, state) async {
          if (state.switchAccountRequest == RequestState.loaded) {
            context.pushNamedRoute(Routes.splash);
          } else if (state.switchAccountRequest == RequestState.error) {
            if (state.switchAccountMessage == 'token not valid') {
              Methods.showToast(
                message:
                    "${StringManager.sessionExpired.tr()} '${state.switchToAccountName}'",
                isLoading: false,
                isError: true,
                context,
              );
              bottomDailog(
                context: context,
                widget: BlocProvider.value(
                  value: di<LoginBloc>(),
                  child: const LoginWithPhoneScreen(
                    login: true,
                  ),
                ),
              );
            } else {
              Methods.showToast(
                message: state.switchAccountMessage,
                isLoading: false,
                isError: true,
                context,
              );
            }
          } else if (state.switchAccountRequest == RequestState.loaded) {
            Methods.showToast(
              context,
              isLoading: true,
            );
          }
        },
        builder: (context, state) {
          final excludedId = MyDataModel.getInstance().uuid.toString();

          final filteredList = (state.myAccounts?.other ?? [])
              .where((item) => item.uuid != excludedId)
              .toList();

          return Scaffold(
            body: SingleChildScrollView(
              child: HandlingDataWidget(
                reqState: state.myAccountsRequest,
                title: '',
                subTitle: '',
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(width: 50.w),
                        Text(StringManager.switchAccount.tr(),
                            style: context.bodyMedium
                                .size(20)
                                .bold
                                .colorExt(ColorManager.blackColor,),),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.all(10.w),
                      child:SwitchUserInfoRow(user_:state.myAccounts?.current ,isSwitch: false,)
                    ),
                    if (filteredList.isNotEmpty)
                      ListView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: filteredList.length,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return Padding(
                              padding:  context.paddingOnly(start: 10),
                              child: SwitchUserInfoRow(
                                 isSwitch: true,
                                user_: filteredList[index],
                              ),
                            );
                          }),
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        bottomDailog(
                          context: context,
                          widget: BlocProvider.value(
                            value: di<LoginBloc>(),
                            child: const LoginWithPhoneScreen(
                              login: false,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.all(10.h),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  Colors.grey.withValues(alpha: (0.2)),
                              radius: 30.r,
                              child: const Icon(
                                Icons.add,
                                color: Colors.grey,
                                size: 40,
                              ),
                            ),
                            10.wBox,
                            Text(
                              StringManager.addAccount.tr(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
