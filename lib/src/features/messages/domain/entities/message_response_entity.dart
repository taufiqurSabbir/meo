import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';


class MessageResponseEntity extends Equatable {
  final MessagesEntity messagesEntity;
  final UserChatEntity userChatEntity;

  const MessageResponseEntity({
    required this.messagesEntity,
    required this.userChatEntity,
  });

  @override
  List<Object?> get props => [
    messagesEntity,
    userChatEntity,
  ];
}