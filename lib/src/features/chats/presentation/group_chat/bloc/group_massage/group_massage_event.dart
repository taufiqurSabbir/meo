part of'group_massage_bloc.dart';

abstract class BaseGroupMassageEvent extends Equatable{
  const BaseGroupMassageEvent();
  @override
  List<Object?> get props => [
  ];
}

class GetGroupMassageEvent extends BaseGroupMassageEvent {}

class GetMoreGroupMassageEvent extends BaseGroupMassageEvent {
  final String page;
  const GetMoreGroupMassageEvent({required this.page});

  @override
  List<Object?> get props => [
    page
  ];
}

class GetGroupChatMessageReelTime extends BaseGroupMassageEvent {
  final GroupChatModel message;
  const GetGroupChatMessageReelTime({required this.message});
  @override
  List<Object?> get props => [
    message
  ];
}

class PostGroupChatEvent extends BaseGroupMassageEvent {
  final String message;
  final String? url;
  const PostGroupChatEvent({required this.message,this.url});
  @override
  List<Object?> get props => [
    message,
    url
  ];
}
class SubscribeGroupChatEvent extends BaseGroupMassageEvent {}
class ListenToGroupChatEvent extends BaseGroupMassageEvent {}

class ResetAllStatEvent extends BaseGroupMassageEvent {

}