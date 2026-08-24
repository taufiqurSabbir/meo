import 'dart:convert';

import 'package:general/src/core/index.dart';
import 'package:general/src/features/chats/domain/usecases/fetch_chat_request_uc.dart';
import 'package:general/src/features/messages/messages.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_chats_use_case.dart';


part 'chat_request_event.dart';
part 'chat_request_state.dart';

class FetchChatRequestBloc
    extends Bloc<BaseFetchChatRequestEvent, FetchChatRequestState> {
  final FetchChatRequestUC _fetchChatsRequestUc;
  final ListenToChatsUseCase _listenToChatsUseCase;

  bool isLoadingMore = false;
  int currentChatId = -1;

  FetchChatRequestBloc(
    this._listenToChatsUseCase,
    this._fetchChatsRequestUc,
  ) : super(const FetchChatRequestState()) {
    on<GetChatRequestUsersEvent>(
      (event, emit) async {
        if (event.isLoading == true) {
          emit(state.copyWith(reqState: RequestState.loading));
        }
        final result = await _fetchChatsRequestUc();
        result.fold(
          (left) {
            emit(
              state.copyWith(
                error: left,
                reqState: handleErrorResponse(left),
              ),
            );
          },
          (right) {
            emit(
              state.copyWith(
                totalChatMessages: right.totalChatMessage,
                data: right.userChatEntity,
                reqState: handleLoadedResponse<List<UserChatEntity>>(
                    right.userChatEntity),
              ),
            );
            _listenToChat();
          },
        );
      },
    );

    on<HandleGetChatRequestEventPusher>((event, emit) async {
      emit(state.copyWith(data: event.data, reqState: RequestState.loaded));
    });

    on<UpdateDataLocally>((event, emit) async {
      final List<UserChatEntity> res = List<UserChatEntity>.from(state.data);
      res.removeWhere((element) => element.chatId == event.chatId);
      res.insert(0, event.userChatEntity);
      emit(state.copyWith(data: res));
    });

    on<RemoveLocalChatRequestUserEvent>((event, emit) async {
      List<UserChatEntity> res = List<UserChatEntity>.from(state.data);
      res.removeWhere((element) => element.chatId == event.chatId);
      if (res.isEmpty) {
        emit(state.copyWith(data: res, reqState: RequestState.empty));
        return;
      }
      emit(state.copyWith(data: res));
    });

    on<ReadMessageEvent>((event, emit) {
      final List<UserChatEntity> user_ = List<UserChatEntity>.from(state.data);
      final int index =
          user_.indexWhere((element) => element.chatId == event.chatId);
      if (index != -1) {
        user_[index] = user_[index].copyWith(unreadMessage: 0);
      }
      emit(state.copyWith(data: user_, reqState: RequestState.loaded));
    });

    on<UpdateTotalMessagesRequest>((event, emit) {
      if (event.isIncreased) {
        if (event.counterMessage != 0) {
          emit(state.copyWith(totalChatMessages: 1 + state.totalChatMessages));
        }
      } else {
        for (var x in state.data) {
          if (x.userId.toString() == event.userId) {
            if (x.unreadMessage == 0) {
              break;
            } else {
              emit(state.copyWith(
                  totalChatMessages:
                      state.totalChatMessages - x.unreadMessage));
              break;
            }
          }
        }
      }
    });

    on<RemoveLocalLastMessageEvent>((event, emit) {
      final List<UserChatEntity> user_ = List<UserChatEntity>.from(state.data);
      final int index =
          user_.indexWhere((element) => element.chatId == event.chatId);
      if (index != -1 &&
          event.messageId != -1 &&
          user_[index].lastMessage.id == event.messageId) {
        user_[index] = user_[index].copyWith(
          lastMessage: user_[index].lastMessage.copyWith(senderDeleted: true),
        );
      }
      emit(state.copyWith(data: user_, reqState: RequestState.loaded));
    });
  }

  void _listenToChat() {
    _listenToChatsUseCase().listen(
      (PusherEvent event) {
        if (event.eventName == "getChatUsersBloc") {
          _handlePusherEvents(event);
        } else if (event.eventName == "open_chat") {
          _updateStatusLastMessagesPusherEvents(event);
        }
      },
    );
  }

  void _handlePusherEvents(PusherEvent event) {
    final List<UserChatEntity> res = List<UserChatEntity>.from(state.data);
    UserChatEntity user_ = _getChatModelFromPusher(event);
    res.removeWhere((element) => element.chatId == user_.chatId);
    res.insert(0, user_);
    emit(state.copyWith(data: res, reqState: RequestState.loaded));
    // if (navigatorObserver.currentRoute != Routes.messages){
    di<FetchChatRequestBloc>().add(UpdateTotalMessagesRequest(
        userId: user_.userId.toString(),
        counterMessage: user_.unreadMessage,
        isIncreased: true));
    // }

    // if (currentChatId != user_.chatId) {
      // showNotificationMessage(res);
    // }
  }

  void _updateStatusLastMessagesPusherEvents(PusherEvent event) {
    final List<UserChatEntity> res = List<UserChatEntity>.from(state.data);
    if (res.isEmpty) return;

    final UserChatEntity user_ = _getChatModelFromPusher(event);

    final int index =
        res.indexWhere((element) => element.chatId == user_.chatId);
    if (index != -1) {
      res[index].lastMessage.copyWith(status: 'seen');
      emit(state.copyWith(data: res, reqState: RequestState.loaded));
    }
  }
}

UserChatModel _getChatModelFromPusher(PusherEvent event) {
  return UserChatModel.fromJson(jsonDecode(event.data));
}
