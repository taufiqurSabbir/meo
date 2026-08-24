import 'dart:convert';

import 'package:general/src/features/chats/chats.dart';
import 'package:general/src/features/chats/presentation/group_chat/bloc/group_toggle_app_bar/group_toggle_app_bar_bloc.dart';
import 'package:general/src/features/pusher/domain/usecases/listen_to_group_chat_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/subscribe_group_chat_use_case.dart';
import 'package:general/src/features/pusher/domain/usecases/unsubscribe_group_chat_use_case.dart';

part 'group_massage_event.dart';

part 'group_massage_state.dart';

class GroupMassageBloc extends Bloc<BaseGroupMassageEvent, GroupMessageStates> {
  FetchGroupMessageUC getGroupMassageUseCase;
  SendGroupMassageUC postGroupMassageUseCase;
  final SubscribeGroupChatUseCase subscribeGroupChatUseCase;
  final UnSubscribeGroupChatUseCase unSubscribeGroupChatUseCase;
  final ListenToGroupChatUseCase listenToGroupChatUseCase;
  bool isLoadingMore = false;

  GroupMassageBloc({
    required this.getGroupMassageUseCase,
    required this.postGroupMassageUseCase,
    required this.subscribeGroupChatUseCase,
    required this.unSubscribeGroupChatUseCase,
    required this.listenToGroupChatUseCase,
  }) : super(const GroupMessageStates()) {
    on<GetGroupMassageEvent>(
      (event, emit) async {
        emit(state.copyWith(reqStateData: RequestState.loading));
        final result = await getGroupMassageUseCase.call(null);
        result.fold(
          (left) {
            emit(
              state.copyWith(
                errorMsgData: left,
                reqStateData: RequestState.error,
              ),
            );
          },
          (right) => emit(
            state.copyWith(
              getGroupMessage: right,
              reqStateData: RequestState.loaded,
            ),
          ),
        );
      },
    );

    on<PostGroupChatEvent>(
      (event, emit) async {
        emit(state.copyWith(reqStateSend: RequestState.loading));
        final result = await postGroupMassageUseCase.call(
          GroupMessageParameter(
            mesaage: event.message,
            url: event.url,
            messageId:
                di<ToggleGroupAppBarBloc>().state.replay?.messageId?.toString(),
          ),
        );
        di<ToggleGroupAppBarBloc>().add(const InitGroupAppBarEvent());
        result.fold(
          (left) {
            if (state.isISendLastMessage == true) {
              final List<GroupChatEntity> res =
                  List<GroupChatEntity>.from(state.getGroupMessage ?? []);
              GroupChatEntity lastItem = res[0].copyWith(isErrorMessage: true);
              res[0] = lastItem;
              emit(
                state.copyWith(getGroupMessage: res, isISendLastMessage: false),
              );
            } else {
              emit(
                state.copyWith(
                  errorMsgSend: left,
                  reqStateSend: RequestState.error,
                ),
              );
            }
          },
          (right) {
            emit(
              state.copyWith(
                messageSend: "",
                reqStateSend: RequestState.loaded,
                isISendLastMessage: true,
              ),
            );
            if (right.data != null) {
              final List<GroupChatEntity> res =
                  List<GroupChatEntity>.from(state.getGroupMessage ?? []);
              res.removeAt(0);
              res.insert(0, right.data as GroupChatEntity);
              emit(
                state.copyWith(
                  getGroupMessage: res,
                  reqStateData: RequestState.loaded,
                ),
              );
            }
          },
        );
      },
    );

    on<GetMoreGroupMassageEvent>(
      (event, emit) async {
        isLoadingMore = true;
        var result = await getGroupMassageUseCase.call(event.page);
        result.fold(
          (left) {
            isLoadingMore = false;
            emit(
              state.copyWith(
                errorMsgData: left,
                reqStateData: RequestState.error,
              ),
            );
          },
          (left) {
            isLoadingMore = false;
            if (left != []) {
              emit(
                state.copyWith(
                  getGroupMessage: [...state.getGroupMessage ?? [], ...left],
                  reqStateData: RequestState.loaded,
                ),
              );
            }
          },
        );
      },
    );

    on<GetGroupChatMessageReelTime>((event, emit) async {
      final List<GroupChatEntity>? data = state.getGroupMessage;
      data!.insert(0, event.message);
      Methods.printLog(
          "event.message.group_message -----> ${event.message.groupMessage}");
      emit(state.copyWith(getGroupMessage: data));
    });

    on<SubscribeGroupChatEvent>((event, emit) async {
      await subscribeGroupChatUseCase();
      await groupChatListener();
    });

    on<ResetAllStatEvent>(
          (event, emit) async {
        emit(state.copyWith(reqStateSend : RequestState.idle));

      },
    );
  }

  Future<void> groupChatListener() async {
    Methods.printLog("[GroupChat]3 groupChatListener triggered");

    listenToGroupChatUseCase().listen(
      (PusherEvent event) async {
        if (event.eventName == "getGroupChatBloc") {
          final Map<String, dynamic> event_ = jsonDecode(event.data);

          GroupChatEntity messagesEntity = GroupChatModel.fromJson(event_);


          final List<GroupChatEntity> res =
          List<GroupChatEntity>.from(state.getGroupMessage ?? []);
          //would that line make it replace the first item or add as the first item
          res.insert(0, messagesEntity);
          emit(
            state.copyWith(
              getGroupMessage: res,
              reqStateData: RequestState.loaded,
            ),
          );


          // if (messagesEntity.userId != MyDataModel.getInstance().id) {
          //   final List<GroupChatEntity> res =
          //       List<GroupChatEntity>.from(state.getGroupMessage ?? []);
          // //would that line make it replace the first item or add as the first item
          //   res.insert(0, messagesEntity);
          //   emit(
          //     state.copyWith(
          //       getGroupMessage: res,
          //       reqStateData: RequestState.loaded,
          //     ),
          //   );
          // }
        }
      },
    );
  }



}
