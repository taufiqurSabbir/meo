import 'dart:convert';
import 'dart:math';

import 'package:general/src/core/index.dart';
import 'package:general/src/features/chats/domain/usecases/fetch_chat_uc.dart';
import 'package:general/src/features/messages/messages.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_chats_use_case.dart';

part 'get_users_chat_event.dart';

part 'get_users_chat_state.dart';

class FetchUsersChatBloc
    extends Bloc<BaseGetChatUsersEvent, GetUsersChatState> {
  final FetchChatUC _fetchChatsUC;
  final ListenToChatsUseCase _listenToChatsUseCase;

  bool isLoadingMore = false;
  int currentChatId = -1;

  FetchUsersChatBloc(
    this._listenToChatsUseCase,
    this._fetchChatsUC,
  ) : super(GetUsersChatState(
          scrollController: ScrollController(),
        )) {
    // on<SearchChatUsersEvent>(
    //   (event, emit) async {
    //     if (event.isLoading == true) {
    //       emit(state.copyWith(reqState: RequestState.loading));
    //     }
    //     final result = await _fetchChatsUC(event.userId);
    //     result.fold(
    //       (left) {
    //         emit(
    //           state.copyWith(
    //             error: left,
    //             reqState: handleErrorResponse(left),
    //           ),
    //         );
    //       },
    //       (right) {
    //         emit(
    //           state.copyWith(
    //             data: right.userChatEntity,
    //             totalChatMessages: right.totalChatMessage,
    //             reqState: handleLoadedResponse<List<UserChatEntity>>(
    //                 right.userChatEntity),
    //           ),
    //         );
    //         _listenToChat();
    //       },
    //     );
    //   },
    // );
    on<GetChatUsersEvent>(
      (event, emit) async {
        if (event.isLoading == true) {
          emit(state.copyWith(reqState: RequestState.loading));
        }
        if (event.isRefresh == true) {
          emit(state.copyWith(currentPage: 1));
        }
        final result = await _fetchChatsUC(state.currentPage);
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
                totalChatMessages: right.data!.totalChatMessage,
                reqState: handleLoadedResponse<List<UserChatEntity>>(
                    right.data!.userChatEntity),
                lastPage: right.paginates?.lastPage,
                data: handlePaginationResponse<UserChatEntity>(
                  result: right.data!.userChatEntity,
                  currentList: state.data,
                  currentPage: state.currentPage,
                ),
              ),
            );
            _listenToChat();
          },
        );
      },
    );
    on<AddChatUsersListenerEvent>((event, emit) async {
      final userId = event.userId ?? '';
      Methods.printLog(
          '🟢 [AddChatUsersListenerEvent] Attaching listener for userId: $userId');

      final scrollController = state.scrollController
        ..addListener(() {
          Methods.printLog('👂 Scroll listener triggered for userId: $userId');
          _listener(userId);
        });

      emit(state.copyWith(scrollController: scrollController));
      Methods.printLog('✅ Listener added successfully for userId: $userId');
    });

    on<RemoveChatUsersListenerEvent>((event, emit) async {
      final userId = event.userId ?? '';
      Methods.printLog(
          '🔴 [RemoveChatUsersListenerEvent] Removing listener for userId: $userId');

      final scrollController = state.scrollController
        ..removeListener(() {
          Methods.printLog('🧹 Scroll listener removed for userId: $userId');
          _listener(userId);
        });

      emit(state.copyWith(scrollController: scrollController));
      Methods.printLog('✅ Listener removed successfully for userId: $userId');
    });

    on<HandleGetChatUsersEventPusher>((event, emit) async {
      emit(state.copyWith(data: event.data, reqState: RequestState.loaded));
    });

    on<UpdateDataLocally>((event, emit) async {
      final List<UserChatEntity> res = List<UserChatEntity>.from(state.data);
      res.removeWhere((element) => element.chatId == event.chatId);
      res.insert(0, event.userChatEntity);
      emit(state.copyWith(data: res));
    });

    // on<GetMoreChatUsersEvent>(
    //   (event, emit) async {
    //     isLoadingMore = true;
    //     final result = await _fetchChatsUC('');
    //     result.fold(
    //       (left) {
    //         isLoadingMore = false;
    //         emit(state.copyWith(error: left, reqState: RequestState.error));
    //       },
    //       (right) {
    //         isLoadingMore = false;
    //         if (right.userChatEntity!.isNotEmpty) {
    //           emit(
    //             state.copyWith(
    //               data: [...state.data, ...right.userChatEntity!],
    //               reqState: RequestState.loaded,
    //             ),
    //           );
    //         }
    //       },
    //     );
    //   },
    // );

    on<RemoveLocalChatUserEvent>((event, emit) async {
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

    on<UpdateTotalMessages>((event, emit) {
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
                totalChatMessages: max(
                  0,
                  state.totalChatMessages - x.unreadMessage,
                ),
              ));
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

  void _listener(String params) {
    handleScrollListener(
      controller: state.scrollController,
      currentPage: state.currentPage,
      lastPage: state.lastPage,
      fun: () {
        final int currentPage = state.currentPage + 1;
        emit(state.copyWith(currentPage: currentPage));
        add(
          GetChatUsersEvent(
            userId: params,
            isLoading: false,
          ),
        );
      },
    );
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
    di<FetchUsersChatBloc>().add(UpdateTotalMessages(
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
