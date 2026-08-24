import 'package:general/src/features/auth/auth.dart';
import '../../../chats/chats.dart';

// GroupChatModel
class GroupChatModel extends GroupChatEntity {
  const GroupChatModel({
    super.frameId,
    super.messageId,
    super.uuid,
    super.name,
    super.frame,
    super.groupMessage,
    super.groupImage,
    super.messageCreatedAt,
    super.userId,
    super.profile,
    super.level,
    super.vipLevel,
    super.replay,
    super.hasColorName,
  });

  factory GroupChatModel.fromJson(Map<String, dynamic> json) {
    return GroupChatModel(
      uuid: parseValue<String>(json['uuid'], ''),
      name: parseValue<String>(json['name'], ''),
      frame: parseValue<String>(json['frame'], ''),
      groupMessage: parseValue<String>(json['group_message'], ''),
      groupImage: parseValue<String>(json['group_image'], ''),
      messageCreatedAt: parseValue<String>(json['created_at'], ''),
      userId: parseValue<int>(json['id'], 0),
      messageId:parseValue<int>(json['message_id'], 0) ,
      frameId: parseValue<int>(json['frame_id'], 0),
      profile:  json['profile'] != null
          ? ProfileRoomModel.fromJson(json['profile'] as Map<String, dynamic>)
          : null,
      level: json['level'] != null
          ? LevelModel.fromJson(json['level'] as Map<String, dynamic>)
          : null,
      vipLevel: parseValue<int>(json['vip']['level'], 0),
      hasColorName: parseValue<bool>(json['has_color_name'], false),
      replay: json['replay'] != null
          ? GroupReplayModel.fromJson(json['replay'] as Map<String, dynamic>)
          : null,
    );
  }
}

class GroupReplayModel extends GroupReplayEntity {
  const GroupReplayModel({
    super.frameId,
    super.messageId,
    super.uuid,
    super.name,
    super.frame,
    super.groupMessage,
    super.groupImage,
    super.messageCreatedAt,
    super.userId,
    super.profile,
    super.level,
    super.vipLevel,
    super.hasColorName,
  });

  factory GroupReplayModel.fromJson(Map<String, dynamic> json) {
    return GroupReplayModel(
      uuid:parseValue<String>(json['uuid'], ''),
      name:parseValue<String>(json['name'], ''),
      frame:parseValue<String>(json['frame'], ''),
      groupMessage:parseValue<String>(json['group_message'], ''),
      groupImage:parseValue<String>(json['group_image'], ''),
      messageCreatedAt:parseValue<String>(json['created_at'], ''),
      userId:parseValue<int>(json['id'], 0),
      messageId:parseValue<int>(json['message_id'], 0),
      frameId:parseValue<int>(json['frame_id'], 0),
      // profile: json['profile'] != null
      //     ? ProfileRoomModel.fromJson(json['profile'] as Map<String, dynamic>)
      //     : null,
      // level: json['level'] != null
      //     ? LevelModel.fromJson(json['level'] as Map<String, dynamic>)
      //     : null,
      vipLevel:parseValue<int>(json['vip']['level'], 0),
      hasColorName: parseValue<bool>(json['has_color_name'], false),
    );
  }
}
