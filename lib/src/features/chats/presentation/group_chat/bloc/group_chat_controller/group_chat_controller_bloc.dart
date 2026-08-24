import '../../../../chats.dart';
part 'group_chat_controller_event.dart';
part 'group_chat_controller_state.dart';

class GroupChatBloc extends Bloc<ControllerGroupChatEvent, ControllerGroupChatStates> {

  GroupChatBloc() : super(ControllerGroupChatInitial()) {
    on<GroupChatChangeSwitchEvent>(
      (event, emit) async {
        emit(const GroupChatChangeLoadingState());
        emit(GroupChatChangeSwitchState(state: !event.value));
      },
    );
  }
}
