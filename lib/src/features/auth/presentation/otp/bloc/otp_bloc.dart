import 'dart:async';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/auth/presentation/change_phone/bloc/change_number_bloc.dart';
import 'package:general/src/features/setting/presentation/account_setting/bind_number/bind_number_bloc.dart';

part 'otp_event.dart';

part 'otp_state.dart';

class OtpBloc extends Bloc<OtpEvent, OtpState> {
  final VerifyCodeUC _verifyCodeUC;

  OtpBloc(this._verifyCodeUC)
      : super(
          OtpState(
            // key: GlobalKey<FormState>(),
            code: TextEditingController(),
          ),
        ) {
    on<FetchCodeOTPEvent>(_fetchCodeOTPEvent);
    on<VerifyCodeOTPEvent>(_verifyCodeEvent);
  }

  // Events
  void startTimerCountDown() async {
    state.timer?.cancel();
    emit(state.copyWith(counter: 2 * 60));
    const oneSeconds = Duration(seconds: 1);
    emit(
      state.copyWith(
        timer: Timer.periodic(
          oneSeconds,
          (Timer timer) {
            if (state.counter == 0) {
              timer.cancel();
            } else {
              emit(state.copyWith(counter: state.counter - 1));
            }
          },
        ),
      ),
    );
  }
  void resetTimerCounter({bool cancelTimer = false}) {
    if (cancelTimer) {
      state.timer?.cancel();
    }
    emit(state.copyWith(counter: 0));
  }



  void _fetchCodeOTPEvent(
    FetchCodeOTPEvent event,
    Emitter<OtpState> emit,
  ) {
    emit(state.copyWith(code: event.codeOTP));

  }

  void _verifyCodeEvent(
    VerifyCodeOTPEvent event,
    Emitter<OtpState> emit,
  ) async {

    emit(state.copyWith(reqState: RequestState.loading));
    final result = await _verifyCodeUC(
      AuthParameterUC(
        phone: event.parameter.phone,
        code: state.code.text,
      ),
    );

    result.fold(
      (left) {
        emit(
          state.copyWith(
            reqState: RequestState.error,
            message: NetworkExceptions.getErrorMessage(left),
          ),
        );
        Methods.showToast(event.context, message: state.message, isError: true);
      },
      (right) {
        emit(
          state.copyWith(
            reqState: RequestState.loaded,
            message: right.message,
            // code: "",
          ),
        );
       // Methods.showToast(event.context, message: state.message);
        state.timer?.cancel();
        if (event.parameter.otpType == OtpType.resetPassword) {
          _createPassword(event);
          return;
        }
        if (event.parameter.otpType == OtpType.register) {
          _register(event);
          return;
        }
        if (event.parameter.otpType == OtpType.passwordChange) {
          _forgetPassword(event);
          return;
        }
        if (event.parameter.otpType == OtpType.verifyOldPhone) {
          _changeNumber(event);
          return;
        }
        if (event.parameter.otpType == OtpType.verifyNewPhone) {
          _changeNewPhone(event);
          return;
        }
        if (event.parameter.otpType == OtpType.bindAccount) {

          _bindNumber(event,emit);
          return;
        }
      },
    );
  }

  void _createPassword(VerifyCodeOTPEvent event) {
    event.context.pushNamedRoute(
      Routes.createPassword,
      arguments: {
        "phone": event.parameter.phone,
        "code": state.code.text,
      },
    );
  }

  void _changeNumber(VerifyCodeOTPEvent event) {
    event.context.pushNamedRoute(Routes.changePhoneNewScreen,
        arguments: SendCodeParameter(
          otpType: OtpType.verifyOldPhone,
          phone: event.parameter.phone,
          code: state.code.text,
        ));
  }

  void _register(VerifyCodeOTPEvent event) {
    event.context.read<RegisterBloc>().add(
          RegisterEvent(
            context: event.context,
            parameter: SendCodeParameter(
              phone: event.parameter.phone,
              code: state.code.text,
              password: event.parameter.password,
              otpType: OtpType.register,
            ),
          ),
        );
  }

  void _bindNumber(VerifyCodeOTPEvent event,Emitter<OtpState> emit,) {
    event.context.read<AccountBloc>().add(
      BindNumberEvent(
        buildContext: event.context,
        bindAccountParam: SendCodeParameter(
          phone: event.parameter.phone,
          code:  state.code.text,
          password: event.parameter.password,
          otpType: OtpType.bindAccount,
        ),
      ),
    );
  }

  void _changeNewPhone(VerifyCodeOTPEvent event) {

    event.context.read<ChangePhoneBloc>().add(
          ChangeNumberEvent(
            context: event.context,
            bindAccountParam: SendCodeParameter(
              phone: event.parameter.phone,
              code: event.parameter.newCode,
              newPhone: event.parameter.newPhone,
              newCode : state.code.text,
              password: event.parameter.password,
              otpType: OtpType.verifyNewPhone,
            ),
          ),
        );
  }

  void _forgetPassword(VerifyCodeOTPEvent event) {
    event.context.pushNamedRoute(
      Routes.createNewPassword,
      arguments: {
        "phone": event.parameter.phone,
        "code": state.code.text,
      },
    );
  }
  @override
  Future<void> close() {
    
    state.code.clear();
    state.code.dispose();
    state.timer?.cancel();
    return super.close();
  }
}
