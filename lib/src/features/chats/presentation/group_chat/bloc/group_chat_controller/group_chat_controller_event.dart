part of 'group_chat_controller_bloc.dart';

abstract class ControllerGroupChatEvent extends Equatable {
  const ControllerGroupChatEvent();

  @override
  List<Object> get props => [];
}

class GroupChatChangeSwitchEvent extends ControllerGroupChatEvent {
  final bool value;
  const GroupChatChangeSwitchEvent({required this.value});
}


