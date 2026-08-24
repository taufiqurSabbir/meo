import 'package:general/src/features/setting/domain/entities/get_my_account_entity.dart';
import 'package:general/src/features/setting/domain/entities/switch_account_entity.dart';

import '../../../../../../core/index.dart';

class SwitchAccountState extends Equatable {
  final SwitchLoginAccountEntity? switchAccountEntity;
  final RequestState switchAccountRequest;
  final String switchAccountMessage;
  final String switchToAccountName;

  final MyAccountsEntity? myAccounts;
  final RequestState myAccountsRequest;
  final String myAccountsMessage;

  final String addNewAccount;
  final RequestState addNewAccountState;
  final String addNewAccountError;

  const SwitchAccountState({
    this.switchAccountEntity,
    this.switchAccountRequest = RequestState.loading,
    this.switchAccountMessage = "",
    this.switchToAccountName = "",
    this.myAccounts,
    this.myAccountsRequest = RequestState.loading,
    this.myAccountsMessage = "",
    this.addNewAccount = "",
    this.addNewAccountState = RequestState.loading,
    this.addNewAccountError = "",
  });

  SwitchAccountState copyWith({
    SwitchLoginAccountEntity? switchAccountEntity,
    RequestState? switchAccountRequest,
    String? switchAccountMessage,
    String? switchToAccountName,
    MyAccountsEntity? myAccounts,
    RequestState? myAccountsRequest,
    String? myAccountsMessage,
    String? addNewAccount,
    RequestState? addNewAccountState,
    String? addNewAccountError,
  }) {
    return SwitchAccountState(
      switchAccountEntity: switchAccountEntity ?? this.switchAccountEntity,
      switchAccountRequest: switchAccountRequest ?? this.switchAccountRequest,
      switchAccountMessage: switchAccountMessage ?? this.switchAccountMessage,
      switchToAccountName: switchToAccountName ?? this.switchToAccountName,
      myAccounts: myAccounts ?? this.myAccounts,
      myAccountsRequest: myAccountsRequest ?? this.myAccountsRequest,
      myAccountsMessage: myAccountsMessage ?? this.myAccountsMessage,
      addNewAccount: addNewAccount ?? this.addNewAccount,
      addNewAccountState: addNewAccountState ?? this.addNewAccountState,
      addNewAccountError: addNewAccountError ?? this.addNewAccountError,
    );
  }

  @override
  List<Object?> get props => [
        switchAccountEntity,
        switchAccountRequest,
        switchAccountMessage,
        switchToAccountName,
        myAccounts,
        myAccountsRequest,
        myAccountsMessage,
        addNewAccount,
        addNewAccountState,
        addNewAccountError,
      ];
}
