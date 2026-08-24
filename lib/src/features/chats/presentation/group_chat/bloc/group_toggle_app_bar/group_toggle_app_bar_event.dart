part of 'group_toggle_app_bar_bloc.dart';

sealed class BaseGroupToggleAppBarEvent extends Equatable {
  const BaseGroupToggleAppBarEvent();

  @override
  List<Object?> get props => [];
}
final class InitGroupAppBarEvent extends BaseGroupToggleAppBarEvent {
  const InitGroupAppBarEvent();

}
final class ToggleGroupAppBarEvent extends BaseGroupToggleAppBarEvent {
  final bool isToggle;
  const ToggleGroupAppBarEvent({required this.isToggle});

  @override
  List<Object?> get props => [isToggle];
}

final class ShowGroupReplayBoxEvent extends BaseGroupToggleAppBarEvent {
  final bool isReplying;
  const ShowGroupReplayBoxEvent({required this.isReplying});

  @override
  List<Object?> get props => [isReplying];
}


final class ShowGroupRoomCardEvent extends BaseGroupToggleAppBarEvent {
  final bool? isShowRoomCard;
  const ShowGroupRoomCardEvent({this.isShowRoomCard});
}


final class SelectedGroupMessagesEvent extends BaseGroupToggleAppBarEvent {
  final String messageId;
  final String senderId;
  final String? url;
  final String message;
  final GroupChatEntity groupChatEntity;
  final String messageType;

  const SelectedGroupMessagesEvent({
    required this.messageId,
    required this.senderId,
    this.url,
    required this.message,
    required this.groupChatEntity,
    required this.messageType,
  });

  @override
  List<Object?> get props => [
        messageId,
        senderId,
        url,
        groupChatEntity,
        message,
        messageType,
      ];
}
