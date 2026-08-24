import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room_live/compnents/messages/bloc/messages_event.dart';
import 'package:general/src/features/room_live/compnents/messages/bloc/messages_state.dart';
import 'package:general/src/features/room_live/compnents/messages/controller/messages_model.dart';


class MessagesBloc extends Bloc<MessagesEvent, MessagesState> {
  final List<ChatMessage> _messages = [];
  ScrollController? _scrollController;

  MessagesBloc() : super(const MessagesState()) {
    on<CreateScrollController>(_onCreateScrollController);
    on<AddMessage>(_onAddMessage);
    on<ClearMessages>(_onClearMessages);
  }

  /// 🧩 Create or reuse scroll controller
  void _onCreateScrollController(CreateScrollController event,
      Emitter<MessagesState> emit) {
    _scrollController ??= ScrollController();

    emit(state.copyWith(
      messages: List.from(_messages),
      scrollController: _scrollController,
      requestState: RequestState.loaded,
    ));
  }

  /// 💬 Add new message
  void _onAddMessage(AddMessage event, Emitter<MessagesState> emit) {
    emit(state.copyWith(requestState: RequestState.loading));

    final message = ChatMessage(
      text: event.text,
      senderName: event.senderName,
      senderImage: event.senderImage,
      senderId: event.senderId,
      type: event.type,
      data: event.data ?? {},
    );

    _messages.add(message);

    emit(state.copyWith(
      messages: List.from(_messages),
      requestState: RequestState.loaded,
    ));
  }

  /// 🧹 Clear all messages
  void _onClearMessages(ClearMessages event, Emitter<MessagesState> emit) {
    emit(state.copyWith(requestState: RequestState.loading));

    _messages.clear();

    emit(state.copyWith(
      messages: const [],
      requestState: RequestState.loaded,
    ));
  }

  @override
  Future<void> close() {
    _scrollController?.dispose();
    return super.close();
  }
}