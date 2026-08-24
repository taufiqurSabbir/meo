part of 'user_online_bloc.dart';

abstract class BaseUserOnlineEvent extends Equatable {
  final String? userId;
  const BaseUserOnlineEvent({this.userId});

  @override
  List<Object?> get props => [userId];
}

class UserOnlineEvent extends BaseUserOnlineEvent {
  const UserOnlineEvent({required super.userId});
}
