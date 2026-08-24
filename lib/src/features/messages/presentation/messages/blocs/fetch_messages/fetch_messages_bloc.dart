import 'dart:async';
import 'dart:convert';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/chats/presentation/chats/bloc/manager_get_users_chat/get_users_chat_bloc.dart';
import 'package:general/src/features/messages/messages.dart';
import 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_messages_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_messages_use_case.dart';

part 'fetch_messages_event.dart';
part 'fetch_messages_state.dart';

class FetchMessagesBloc
    extends Bloc<BaseFetchMessagesEvent, FetchMessagesState> {
  final FetchMessagesUC _fetchMessagesUC;
  final CloseChatUC _closeChatUC;
  final SubscribeMessagesUseCase _subscribeMessagesUseCase;
  final UnSubscribeMessagesUseCase _unSubscribeMessagesUseCase;
  final ListenToMessagesUseCase _listenToMessagesUseCase;

  FetchMessagesBloc(
    this._fetchMessagesUC,
    this._closeChatUC,
    this._subscribeMessagesUseCase,
    this._unSubscribeMessagesUseCase,
    this._listenToMessagesUseCase,
  ) : super(
          FetchMessagesState(scrollController: ScrollController()),
        ) {
    on<FetchMessagesEvent>(_fetchMessageEvent);
    on<AddListenerEvent>(_addListenerEvent);
    on<RemoveListenerEvent>(_removeListenerEvent);
    on<AddMessageLocalEvent>(_addMessageLocalEvent);
    on<UpdateMessageIdLocalEvent>(_updateMessageIdLocalEvent);
    on<CloseMessagesEvent>(_closeMessagesEvent);
    on<LocalDeleteMessagesEvent>(_localDeleteMessagesEvent);
    on<LocalUpdateReactMessagesEvent>(_reactEvent);
    on<FinishUploadingVideoEvent>(_finishUploadingVideoEvent);
  }

  Future<void> _fetchMessageEvent(
    FetchMessagesEvent event,
    Emitter<FetchMessagesState> emit,
  ) async {
    if (event.isLoading == true) {
      emit(
        state.copyWith(
          reqState: RequestState.loading,
          isPagination: false,
        ),
      );
    }
    if (event.isFirstPage == true) {
      emit(
        state.copyWith(
          isPagination: false,
          currentPage: 1,
          data: [],
          lastPage: -1,
          userId: event.params.userId,
        ),
      );
    }

    final result = await _fetchMessagesUC(
      (FetchMessagesParamsUC(
        chatId: event.params.chatId,
        page: state.currentPage.toString(),
        userId: event.params.userId,
        messageIds: event.params.messageIds,
        newMessage: event.params.newMessage,
        moveToMessage: event.params.moveToMessage,
        messageIdToMove: event.params.messageIdToMove,
      )),
    );
    result.fold(
      (left) => emit(state.copyWith(
        reqState: handleErrorResponse(left),
        isPagination: false,
      )),
      (right) async {
        emit(
          state.copyWith(
            reqState: handleLoadedResponse<List<MessagesEntity>>(
                right.data?.messages),
            lastPage: right.paginates?.lastPage,
            data: handlePaginationResponse<MessagesEntity>(
              result: right.data?.messages,
              currentList: state.data,
              currentPage: state.currentPage,
            ),
            chatId: right.data?.chatId ?? 0,
            room: right.data?.room,
            isPagination: false,
          ),
        );

        if (state.isUploadingVideo?[event.params.userId] == true &&
            state.currentUploadingVideoUserId?[event.params.userId] ==
                event.params.userId) {
          if (state.currentUploadingVideo?[event.params.userId] != null) {
            add(
              AddMessageLocalEvent(
                  message: state.currentUploadingVideo![event.params.userId]!),
            );
          }
        }

        if (event.isLoading == true) {
          final subscibe = await _subscribeMessagesUseCase(state.chatId);
          subscibe.fold(
            (_) {},
            (_) {
              di<UserOnlineBloc>()
                  .add(UserOnlineEvent(userId: event.params.userId));
            },
          );
          await _listenToChat();
          di<FetchUsersChatBloc>().currentChatId = state.chatId;
          di<FetchUsersChatBloc>().add(ReadMessageEvent(chatId: state.chatId));
        }
      },
    );
  }

  void _listener(FetchMessagesParamsUC params) {
    handleScrollListener(
      controller: state.scrollController,
      currentPage: state.currentPage,
      lastPage: state.lastPage,
      fun: () {
        final int currentPage = state.currentPage + 1;
        emit(state.copyWith(currentPage: currentPage, isPagination: true));
        add(
          FetchMessagesEvent(
            params: FetchMessagesParamsUC(
              userId: state.userId, // params.userId,
              page: '$currentPage',
            ),
            isLoading: false,
          ),
        );
      },
    );
  }

  void _addListenerEvent(
    AddListenerEvent event,
    Emitter<FetchMessagesState> emit,
  ) {
    final scrollController = state.scrollController
      ..addListener(() => _listener(event.params));
    emit(state.copyWith(scrollController: scrollController));
  }

  void _removeListenerEvent(
    RemoveListenerEvent event,
    Emitter<FetchMessagesState> emit,
  ) {
    final scrollController = state.scrollController
      ..removeListener(() => _listener(event.params));
    emit(state.copyWith(scrollController: scrollController));
  }

  Future<void> _listenToChat() async {
    _listenToMessagesUseCase().listen(
      (PusherEvent event) async {
        if (event.eventName == "open_chat") {
          _updateAllStatusMessages();
        } else if (event.eventName == "update-conversation-list") {
          final Map<String, dynamic> event_ = jsonDecode(event.data);
          final MessagesEntity messagesEntity = MessagesModel.fromJson(event_);

          if (Methods.isMe('${messagesEntity.userId}')) return;
          final List<MessagesEntity> res =
              List<MessagesEntity>.from(state.data);
          res.insert(0, messagesEntity);
          emit(state.copyWith(data: res, reqState: RequestState.loaded));
        } else if (event.eventName == "delete-message") {
          final Map<String, dynamic> event_ = jsonDecode(event.data);
          final List<String> data = List<String>.from(event_['message_id']);
          di<FetchMessagesBloc>().add(
            LocalDeleteMessagesEvent(
              params: FetchMessagesParamsUC(
                  messageIds: data.map((e) => int.parse(e)).toList()),
            ),
          );
        } else if (event.eventName == "react-event") {
          final Map<String, dynamic> event_ = jsonDecode(event.data);
          final MessagesEntity messagesEntity = MessagesModel.fromJson(event_);
          final List<MessagesEntity> res =
              List<MessagesEntity>.from(state.data);
          int? index =
              res.indexWhere((message) => message.id == messagesEntity.id);
          res[index] = res[index].copyWith(reacts: messagesEntity.reacts);
          emit(state.copyWith(data: res, reqState: RequestState.loaded));
        }
      },
    );
  }

  void _reactEvent(
    LocalUpdateReactMessagesEvent event,
    Emitter<FetchMessagesState> emit,
  ) {
    final ToggleAppBarBloc toggleBloc = di<ToggleAppBarBloc>();
    final List<MessagesEntity> res = List<MessagesEntity>.from(state.data);
    int? index = res.indexWhere(
      (message) =>
          '${message.id}' ==
          toggleBloc.state.messageSelectionMap.values.first.messageId,
    );
    if (index == -1) return;
    final List<ReactEntity> updatedReacts =
        List<ReactEntity>.from(res[index].reacts ?? []);
    if (updatedReacts.isEmpty) {
      updatedReacts.add(ReactEntity(react: event.reactType));
    } else {
      final int reactIndex = updatedReacts.indexWhere((element) =>
          '${element.userReact?.userId}' == '${MyDataModel.getInstance().id}');

      if (reactIndex != -1) {
        if (updatedReacts[reactIndex].react == event.reactType) {
          updatedReacts.removeAt(reactIndex);
        } else {
          updatedReacts[reactIndex] = updatedReacts[reactIndex].copyWith(
            react: event.reactType,
          );
        }
      }
    }

    res[index] = res[index].copyWith(reacts: updatedReacts);
    emit(state.copyWith(data: res, reqState: RequestState.loaded));
  }

  void _updateAllStatusMessages() {
    final List<MessagesEntity> res = List<MessagesEntity>.from(state.data);
    if (res.isEmpty) return;
    for (final message in res) {
      message.copyWith(status: 'seen');
    }
    emit(state.copyWith(data: res, reqState: RequestState.loaded));
  }

  /*  void _deleteMessages(
    LocalDeleteMessagesEvent event,
    Emitter<FetchMessagesState> emit,
  ) {
    final List<MessagesEntity> res = List<MessagesEntity>.from(state.data);
    for (int i = 0; i < (event.params.messageIds?.length ?? 0); i++) {
      for (MessagesEntity element in res) {
        if ('${element.id}' == '${event.params.messageIds?[i]}') {
          element = element.copyWith(receiverDeleted: true);
          element = element.copyWith(senderDeleted: true);
        }
        emit(state.copyWith(data: res));
      }

      for (MessagesEntity element in res) {
        if ('${element.id}' == '${event.params.messageIds?[i]}') {
          element = element.copyWith(receiverDeleted: true);
          element = element.copyWith(senderDeleted: true);
          Methods.printLog('add_message_local_event =========> ${element}');
          emit(state.copyWith(data: res));
        }
      }
    }

  } */

  void _localDeleteMessagesEvent(
    LocalDeleteMessagesEvent event,
    Emitter<FetchMessagesState> emit,
  ) {
    di<ToggleAppBarBloc>().add(const InitAppBarEvent());
    final List<MessagesEntity> res = List<MessagesEntity>.from(state.data);

    for (int i = 0; i < (event.params.messageIds?.length ?? 0); i++) {
      final messageId = event.params.messageIds?[i];

      for (int j = 0; j < res.length; j++) {
        if ('${res[j].id}' == '$messageId') {
          res[j] = res[j].copyWith(
            receiverDeleted: true,
            senderDeleted: true,
          );
        }
      }
      di<FetchUsersChatBloc>().add(RemoveLocalLastMessageEvent(
          chatId: state.chatId, messageId: messageId ?? -1));
    }

    emit(state.copyWith(data: res));
  }

  Future<void> _addMessageLocalEvent(
    AddMessageLocalEvent event,
    Emitter<FetchMessagesState> emit,
  ) async {
    final List<MessagesEntity> res = List<MessagesEntity>.from(state.data);

    res.insert(0, event.message);
    emit(state.copyWith(data: res, reqState: RequestState.loaded));

    if (event.isUploadingVideo == true) {
      Map<String, MessagesEntity>? currentUploadingVideo =
          state.currentUploadingVideo ?? {};
      Map<String, bool>? isUploadingVideo = state.isUploadingVideo ?? {};
      Map<String, String>? currentUploadingVideoUserId =
          state.currentUploadingVideoUserId ?? {};
      currentUploadingVideo[event.userId.toString()] = event.message;
      isUploadingVideo[event.userId.toString()] = true;
      currentUploadingVideoUserId[event.userId.toString()] = event.userId ?? '';
      emit(state.copyWith(
          currentUploadingVideo: currentUploadingVideo,
          isUploadingVideo: isUploadingVideo,
          currentUploadingVideoUserId: currentUploadingVideoUserId));
    }
  }

  Future<void> _updateMessageIdLocalEvent(
    UpdateMessageIdLocalEvent event,
    Emitter<FetchMessagesState> emit,
  ) async {
    final List<MessagesEntity> res = List<MessagesEntity>.from(state.data);
    res[0] = res.first.copyWith(id: int.parse(event.messageId));
    res[0] = event.message;

    emit(state.copyWith(data: res, reqState: RequestState.loaded));
  }

  Future<void> _closeMessagesEvent(
    CloseMessagesEvent event,
    Emitter<FetchMessagesState> emit,
  ) async {
    emit(state.copyWith(data: [], currentPage: 1));
    await _unSubscribeMessagesUseCase(state.chatId);
    await _closeChatUC(state.chatId);
  }

  Future<void> _finishUploadingVideoEvent(
    FinishUploadingVideoEvent event,
    Emitter<FetchMessagesState> emit,
  ) async {
    MessageVideoWidgetState.currentTime[event.videoId] = -1;

    Map<String, MessagesEntity>? currentUploadingVideo =
        state.currentUploadingVideo ?? {};
    Map<String, bool>? isUploadingVideo = state.isUploadingVideo ?? {};
    Map<String, String>? currentUploadingVideoUserId =
        state.currentUploadingVideoUserId ?? {};
    currentUploadingVideo.remove(event.userId.toString());

    isUploadingVideo[event.userId.toString()] = false;
    currentUploadingVideoUserId[event.userId.toString()] = "";
    emit(state.copyWith(
        currentUploadingVideo: currentUploadingVideo,
        isUploadingVideo: isUploadingVideo,
        currentUploadingVideoUserId: currentUploadingVideoUserId));
  }
}
