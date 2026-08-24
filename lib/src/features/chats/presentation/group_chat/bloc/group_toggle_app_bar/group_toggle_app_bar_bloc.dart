import 'package:general/src/core/index.dart';
import 'package:general/src/features/chats/domain/entities/group_chat_entity.dart';
import 'package:general/src/features/messages/presentation/messages/blocs/text_field_bloc/text_field__bloc.dart';
// import 'package:general/src/features/messages/presentation/messages/blocs/text_field_bloc/text_field__bloc.dart';

part 'group_toggle_app_bar_event.dart';
part 'group_toggle_app_bar_state.dart';

class ToggleGroupAppBarBloc
    extends Bloc<BaseGroupToggleAppBarEvent, ToggleGroupAppBarState> {
  ToggleGroupAppBarBloc() : super(const ToggleGroupAppBarState()) {
    on<InitGroupAppBarEvent>(_initAppBarEvent);
    on<ToggleGroupAppBarEvent>(_toggleEvent);
    on<ShowGroupReplayBoxEvent>(_showReplayBoxEvent);

    on<SelectedGroupMessagesEvent>(_selectedMessagesEvent);
    on<ShowGroupRoomCardEvent>(_showRoomCardEvent);
  }

  void _toggleEvent(
    ToggleGroupAppBarEvent event,
    Emitter<ToggleGroupAppBarState> emit,
  ) {
    if (state.counter > 0) {
      emit(
        state.copyWith(
          isToggle: event.isToggle,
          isReplying: false,
          isShowMore: false,
          messageSelectionMap: state.messageSelectionMap..clear(),
          counter: 0,
          isReplayNull: true,
          isShowEmoje: false,
        ),
      );
    }
    emit(state.copyWith(isToggle: event.isToggle));
  }

  void _showRoomCardEvent(
    ShowGroupRoomCardEvent event,
    Emitter<ToggleGroupAppBarState> emit,
  ) {
    emit(state.copyWith(isShowRoomCard: event.isShowRoomCard));
  }

  void _showReplayBoxEvent(
    ShowGroupReplayBoxEvent event,
    Emitter<ToggleGroupAppBarState> emit,
  ) {
    di<TextFieldBloc>().stopRecord();
    emit(
      state.copyWith(
        isReplying: event.isReplying,
        isShowMore: false,
        isShowEmoje: false,
      ),
    );
  }

  void _selectedMessagesEvent(
    SelectedGroupMessagesEvent event,
    Emitter<ToggleGroupAppBarState> emit,
  ) {
    final Map<int, MessageData> messages = Map.from(state.messageSelectionMap);
    final int messageId = int.parse(event.messageId);

    if (messages.containsKey(messageId)) {
      messages.remove(messageId);
      int counter = state.counter - 1;

      final replayData = messages.length == 1 ? messages.values.first : null;

      emit(
        state.copyWith(
          messageSelectionMap: messages,
          counter: counter,
          userId: '-1',
          replay: GroupReplayEntity(
            userId: int.parse(replayData?.senderId ?? '-1'),
            groupImage: replayData?.messageImage,
            groupMessage: replayData?.message,
            name: replayData?.senderName,
            messageId: int.parse(replayData?.messageId ?? '-1'),
          ),
          isShowMore: false,
          isShowEmoje: false,
        ),
      );
    } else {
      final newMessageData = MessageData(
        senderId: event.groupChatEntity.userId?.toString(),
        isSelected: true,
        url: event.groupChatEntity.groupImage ,
        message: event.groupChatEntity.groupMessage,
        senderName: event.groupChatEntity.name,
        messageImage:event.groupChatEntity.groupImage ,
        messageType:
            (event.groupChatEntity.groupImage ?? '') != '' ? "img" : "text",
        messageId: event.groupChatEntity.messageId?.toString(),
      );
      // messages[messageId] = newMessageData;
      messages.clear();
      messages[messageId] = newMessageData;
      // int counter = state.counter + 1;
      int counter =  1;

      final replayData = messages.length == 1 ? messages.values.first : null;

      emit(
        state.copyWith(
          messageSelectionMap: messages,
          counter: counter,
          userId: messages.length == 1 ? event.senderId : "-1",
          replay: GroupReplayEntity(
            userId: int.parse(replayData?.senderId ?? '-1'),
            groupImage: replayData?.messageImage,
            groupMessage: replayData?.message,
            name: replayData?.senderName,
            messageId: int.parse(replayData?.messageId ?? '-1'),
          ),
          isShowMore: false,
          isShowEmoje: false,
        ),
      );
    }

    if (state.counter == 0) {
      messages.clear();
      emit(
        state.copyWith(
          messageSelectionMap: messages,
          userId: "-1",
          isReplayNull: true,
          counter: 0,
          isReplying: false,
          isToggle: false,
          isShowMore: false,
          isShowEmoje: false,
        ),
      );
    }
  }

  void _initAppBarEvent(
    InitGroupAppBarEvent event,
    Emitter<ToggleGroupAppBarState> emit,
  ) {
    Map<int, MessageData>? messages;
    if (state.messageSelectionMap.isNotEmpty) {
      messages = Map.from(state.messageSelectionMap);
      messages.clear();
    }
    emit(
      state.copyWith(
        messageSelectionMap: messages,
        userId: "-1",
        isReplayNull: true,
        counter: 0,
        isReplying: false,
        isToggle: false,
        isShowMore: false,
        isShowEmoje: false,
      ),
    );
  }

  List<int> messagesId() => state.messageSelectionMap.keys.toList();
}
