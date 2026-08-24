import 'dart:io';

import 'package:general/src/features/auth/presentation/auth_platform/bloc/auth_platform_bloc.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_bloc.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_event.dart';

import '../../../../../../../reels_viewer/reels_viewer.dart';


class ThirdPartyAddAccount extends StatelessWidget {
  const ThirdPartyAddAccount({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.paddingSymmetric(
        horizontal: 30.w,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BlocListener<AuthPlatformBloc, AuthPlatformState>(
            bloc: di<AuthPlatformBloc>(),
            listener: (context, state) {
              if (state.requestStateGoogle.isLoaded ) {
                di<SwitchAccountBloc>().add(AddNewAccountEvent(state.userDataWithGoogle!.data.authToken!,));
                Navigator.pop(context);
                // di<SwitchAccountBloc>().add(GetMyAccountsEvent());
              } else if (state.requestStateGoogle.isError) {
                Methods.showToast(context,message: state.msgErrorGoogle,isError: true,);
              } else if (state.requestStateGoogle.isLoading) {
                Methods.showToast(context,isLoading: true,);
              }
            },
            child: BlocBuilder<AuthPlatformBloc, AuthPlatformState>(
              bloc: di<AuthPlatformBloc>(),
              builder: (context, state) {
                return GoogleAppleButton(
                  isLoading: state.requestStateGoogle.isLoading,
                  onPressed: () {
                    di<AuthPlatformBloc>().add(SignInGoogleEvent(context: context,isAddAccount: true));
                  },

                  image: AssetsManager.google,
                );
              },
            ),
          ),
          if (Platform.isIOS) ...[
            15.wBox,
            GoogleAppleButton(
              isLoading: di<AuthPlatformBloc>().state.requestStateGoogle
                  .isLoading,
              onPressed: () {
                di<AuthPlatformBloc>()
                    .add(SignInAppleEvent(context: context));
              },

              image: AssetsManager.apple,
            )
          ],
        ],
      ),
    );
  }
}

class GoogleAppleButton extends StatelessWidget {
  const GoogleAppleButton({
    super.key,
    this.onPressed,
    this.isLoading = false,
    required this.image,
  });

  final void Function()? onPressed;
  final bool isLoading;
  final String image;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        elevation: 0,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r)
        ),
        backgroundColor: Colors.white,
        shadowColor: ColorManager.transparent,
        padding: context.paddingZero(),


      ),
      child: isLoading == true
          ? LoadingWidget(
        color: ColorManager.primary,
      ) : Align(
        alignment: Alignment.centerLeft,
        child: Image.asset(
          image,
          scale: 3.8,
        ),
      ),
    );
  }
}
