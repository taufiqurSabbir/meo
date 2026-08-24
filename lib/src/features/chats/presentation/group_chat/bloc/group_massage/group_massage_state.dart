part of'group_massage_bloc.dart';

class GroupMessageStates extends Equatable {
  final List<GroupChatEntity>? getGroupMessage ;
  final NetworkExceptions? errorMsgData;
  final RequestState reqStateData;

  final String? messageSend ;
  final NetworkExceptions? error;
  final RequestState reqStateSend;
final bool isISendLastMessage;
  const GroupMessageStates({
    this.getGroupMessage ,
    this.errorMsgData ,
    this.reqStateData = RequestState.idle,

    this.messageSend ,
    this.error ,
    this.reqStateSend = RequestState.idle,
    this.isISendLastMessage = true,
  });

  GroupMessageStates copyWith({

    List<GroupChatEntity>? getGroupMessage,
    NetworkExceptions? errorMsgData,
    RequestState? reqStateData,

    String? messageSend,
    NetworkExceptions? errorMsgSend,
    RequestState? reqStateSend,

    bool? isISendLastMessage,
  }) {
    return GroupMessageStates(
      getGroupMessage: getGroupMessage ?? this.getGroupMessage,
      errorMsgData: errorMsgData ?? this.errorMsgData,
      reqStateData: reqStateData ?? this.reqStateData,

      messageSend: messageSend ?? this.messageSend,
      error: errorMsgSend ?? error,
      reqStateSend: reqStateSend ?? this.reqStateSend,
      isISendLastMessage: isISendLastMessage ?? this.isISendLastMessage,
    );
  }

  @override
  List<Object?> get props => [
    getGroupMessage,
    errorMsgData,
    reqStateData,
    messageSend,
    reqStateSend,
    reqStateSend,
    isISendLastMessage,
  ];
}