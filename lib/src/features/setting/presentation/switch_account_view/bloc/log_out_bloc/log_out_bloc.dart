import 'package:firebase_auth/firebase_auth.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/setting/domain/use_case/log_out_uc.dart';

part 'log_out_event.dart';

part 'log_out_state.dart';

class LogOutBloc extends Bloc<BaseLogOutEvent, BaseLogOutState> {
  final LogOutUseCase logOutUseCase;

  LogOutBloc({required this.logOutUseCase}) : super(const LogOutInitial()) {
    on<LogOutEvent>((event, emit) async {
      final result = await logOutUseCase();

      result.fold((left) {
        emit(LogOutError(NetworkExceptions.getErrorMessage(left)));
        // await di.reset();
        // await DependencyInjectionService.init();
      }, (right) async {
        emit(LogOutSuccess(right.message));
        await FirebaseAuth.instance.signOut();

        await di.reset();
        await DependencyInjectionService.init();
      });
    });
  }
}
