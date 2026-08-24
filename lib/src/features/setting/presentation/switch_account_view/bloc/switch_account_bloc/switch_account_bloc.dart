import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:general/src/features/setting/domain/use_case/add_new_account_us.dart';
import 'package:general/src/features/setting/domain/use_case/get_my_accounts_us.dart';
import 'package:general/src/features/setting/domain/use_case/switch_account_uc.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_event.dart';
import 'package:general/src/features/setting/presentation/switch_account_view/bloc/switch_account_bloc/switch_account_state.dart';
import '../../../../../../core/index.dart';

class SwitchAccountBloc
    extends Bloc<BaseSwitchAccountEvent, SwitchAccountState> {
  final GetMyAccountsUseCase getMyAccountsUseCase;
  final AddNewAccountUseCase addNewAccountUseCase;
  final SwitchAccountUseCase switchAccountUseCase;

  SwitchAccountBloc(
      {required this.getMyAccountsUseCase,
      required this.addNewAccountUseCase,
      required this.switchAccountUseCase})
      : super(const SwitchAccountState()) {
    on<GetMyAccountsEvent>(_getMyAccount);
    on<AddNewAccountEvent>(_addNewAccount);
    on<SwitchAccountEvent>(_switchAccount);
  }

  FutureOr<void> _getMyAccount(
      GetMyAccountsEvent event, Emitter<SwitchAccountState> emit) async {
    emit(state.copyWith(myAccountsRequest: RequestState.loading));
    final result = await getMyAccountsUseCase();

    result.fold(
      (left) => emit(
        state.copyWith(
          myAccountsRequest: handleErrorResponse(left),
          myAccountsMessage: NetworkExceptions.getErrorMessage(left),
        ),
      ),
      (right) async {
        emit(
          state.copyWith(
              myAccountsRequest: handleLoadedResponse(right.data),
              myAccounts: right.data),
        );
      },
    );
  }

  FutureOr<void> _addNewAccount(
      AddNewAccountEvent event, Emitter<SwitchAccountState> emit) async {
    emit(state.copyWith(addNewAccountState: RequestState.loading));
    final result = await addNewAccountUseCase(event.newToken);

    result.fold(
      (left) {
        emit(
          state.copyWith(
            addNewAccountState: handleErrorResponse(left),
            addNewAccountError: NetworkExceptions.getErrorMessage(left),
          ),
        );
        Methods.showToast(navKey.currentState!.context,
            message: state.addNewAccountError, isError: true);
      },
      (right) async {
        emit(
          state.copyWith(
              addNewAccountState: handleLoadedResponse(right.data),
              addNewAccount: right.data),
        );
        Methods.showToast(navKey.currentState!.context, message: right.message);
        add(GetMyAccountsEvent());
      },
    );
  }

  FutureOr<void> _switchAccount(
      SwitchAccountEvent event, Emitter<SwitchAccountState> emit) async {
    emit(state.copyWith(switchAccountRequest: RequestState.loading));
    final result = await switchAccountUseCase(event.param);

    result.fold(
      (left) => emit(
        state.copyWith(
          switchAccountRequest: handleErrorResponse(left),
          switchAccountMessage: NetworkExceptions.getErrorMessage(left),
          switchToAccountName: event.param.name,
        ),
      ),
      (right) async {
        emit(
          state.copyWith(
              switchAccountRequest: handleLoadedResponse(right.data),
              switchAccountEntity: right.data),
        );
        await FirebaseAuth.instance.signOut();
        await di.reset();
        await DependencyInjectionService.init();
        await Methods.saveUserToken(token_: right.data?.authToken.toString());
        await Methods.saveUserLoginAccountIdToken(
          token: right.data?.authToken.toString() ?? '',
          accountId: right.data?.id.toString() ?? '',
        );
      },
    );
  }
}
