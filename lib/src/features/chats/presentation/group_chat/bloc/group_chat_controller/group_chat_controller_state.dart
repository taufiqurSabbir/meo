part of 'group_chat_controller_bloc.dart';

abstract class ControllerGroupChatStates extends Equatable {
  const ControllerGroupChatStates();

  @override
  List<Object> get props => [];
}

class ControllerGroupChatInitial extends ControllerGroupChatStates {}

class GroupChatChangeSwitchState extends ControllerGroupChatStates {
  final bool state;

  const GroupChatChangeSwitchState(
      {required this.state});
}

class GroupChatChangeLoadingState extends ControllerGroupChatStates {

  const GroupChatChangeLoadingState();
}




