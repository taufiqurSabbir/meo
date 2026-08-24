


import 'package:general/src/features/messages/messages.dart';

class MessageResponseModel extends MessageResponseEntity {

  const MessageResponseModel({
    required super.messagesEntity,
    required super.userChatEntity,
  });

  factory MessageResponseModel.fromJson(Map<String, dynamic> json) {
    return MessageResponseModel(
      messagesEntity: MessagesModel.fromJson(json['message']),
      userChatEntity: UserChatModel.fromJson(json['card']),
    );
  }


}