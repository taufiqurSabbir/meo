import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';

part 'send_code_event.dart';
part 'send_code_state.dart';

class SendCodeBloc extends Bloc<BaseSendCodeEvent, SendCodeState> {
  final SendCodeUc _sendCodeUc;

  SendCodeBloc(this._sendCodeUc) : super(const SendCodeState()) {
    on<SendCodeEvent>(_sendCodeEvent);
  }

  // Events
  Future<void> _sendCodeEvent(
    SendCodeEvent event,
    Emitter<SendCodeState> emit,
  ) async {
    emit(state.copyWith(requestState: RequestState.loading));
    final result = await _sendCodeUc(event.parameter.phone);
    result.fold(
      (left) {
        emit(
          state.copyWith(
            requestState: RequestState.error,
            message: NetworkExceptions.getErrorMessage(left),
          ),
        );
        Methods.showToast(event.context, message: state.message, isError: true);
        di<OtpBloc>().startTimerCountDown();
      },
      (right) {
        emit(
          state.copyWith(
            requestState: RequestState.loaded,
            message: right.message,
          ),
        );
        Methods.printLog("MESSAGE${state.message}");
        di<OtpBloc>().startTimerCountDown();
        Methods.showToast(event.context, message: state.message);
      /*  if (event.isResend == false) {
          event.context.pushNamedRoute(Routes.otp, arguments: event.parameter);
        }*/
      },
    );
  }
}
