// import 'package:general/src/features/chats/domain/entities/user_chat_entity.dart';

// class UserChatModel extends UserChatEntity {
//    const UserChatModel({
//     required super.userId,
//     required super.chatId,
//     required super.unreadMessage,
//     required super.name,
//     required super.image,
//     required super.hasColorName,
//     required super.lastMessage,
//   });

//   factory UserChatModel.fromJson(Map<String, dynamic> json) {
//     return UserChatModel(
//       userId: json['user_id'] ?? 0,
//       chatId: json['chat_id'] ?? 0,
//       unreadMessage: json['unread_message'] ?? 0,
//       name: json['name'] ?? '',
//       image: json['img'] ?? '',
//       hasColorName: json['has_color_name'] ?? false,
//       lastMessage: json['last_message'] == null
//           ?  const LastMessageModel() // Empty instance
//           : LastMessageModel.fromJson(json['last_message']),
//     );
//   }

// }
// class LastMessageModel extends LastMessageEntity {
//    const LastMessageModel({
//     super.id,
//     super.senderId,
//     super.message,
//     super.type,
//     super.time,
//     super.status,
//   });

//   factory LastMessageModel.fromJson(Map<String, dynamic> json) {
//     return LastMessageModel(
//       id: json['id'] ?? 0,
//       senderId: json['user_id'] ?? 0,
//       message: json['message'] ?? '',
//       type: json['type'] ?? '',
//       time: json['created_at'] ?? '',
//       status: json['status'] ?? '',
//     );
//   }

// }

