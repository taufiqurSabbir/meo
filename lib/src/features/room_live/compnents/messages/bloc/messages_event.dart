import 'package:equatable/equatable.dart';

abstract class MessagesEvent extends Equatable {
  const MessagesEvent();

  @override
  List<Object?> get props => [];
}

class AddMessage extends MessagesEvent {
  final String text;
  final String senderName;
  final String senderImage;
  final String type;
  final Map<String, dynamic>? data;
  final int senderId;

  const AddMessage(
      {required this.text,
      required this.senderName,
      required this.senderImage,
      required this.type,
      this.data,
      required this.senderId});

  @override
  List<Object?> get props => [
        text,
        senderName,
        senderImage,
        senderId,
        type,
        data,
      ];
}

class ClearMessages extends MessagesEvent {}

class CreateScrollController extends MessagesEvent {}
