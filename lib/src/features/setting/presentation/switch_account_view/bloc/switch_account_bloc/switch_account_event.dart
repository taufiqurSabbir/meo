import '../../../../../../core/base/parameters.dart';

abstract class BaseSwitchAccountEvent {}

class GetMyAccountsEvent extends BaseSwitchAccountEvent {}

class AddNewAccountEvent extends BaseSwitchAccountEvent {
  final String newToken;

  AddNewAccountEvent(this.newToken);
}

class SwitchAccountEvent extends BaseSwitchAccountEvent {
  final SwitchAccountParam param;

  SwitchAccountEvent(this.param);
}
