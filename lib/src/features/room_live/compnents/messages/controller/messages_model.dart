import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  final String text;
  final String senderName;
  final String senderImage;
  final String type;
  final Map<String, dynamic>? data;
  final int senderId;

  const ChatMessage({
    required this.text,
    required this.senderName,
    required this.senderImage,
    required this.senderId,
    required this.type,
    required this.data,
  });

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
