// GroupChatEntity
import 'package:general/src/features/auth/auth.dart';
import '../../chats.dart';

class GroupChatEntity extends Equatable {
  final int? userId;
  final int? messageId;
  final int? frameId;
  final int? vipLevel;
  final String? uuid;
  final String? name;
  final String? frame;
  final String? groupMessage;
  final String? groupImage;
  final String? messageCreatedAt;
  final ProfileRoomEntity? profile;
  final LevelEntity? level;
  final bool? hasColorName;
  final bool? isErrorMessage;
  final GroupReplayEntity? replay;

  const GroupChatEntity({
    this.userId,
    this.messageId,
    this.frameId,
    this.vipLevel,
    this.uuid,
    this.name,
    this.frame,
    this.groupMessage,
    this.groupImage,
    this.messageCreatedAt,
    this.profile,
    this.level,
    this.hasColorName,
    this.replay,
    this.isErrorMessage = false,
  });

  GroupChatEntity copyWith({
    int? userId,
    int? messageId,
    int? frameId,
    int? vipLevel,
    String? uuid,
    String? name,
    String? frame,
    String? groupMessage,
    String? groupImage,
    String? messageCreatedAt,
    ProfileRoomEntity? profile,
    LevelEntity? level,
    bool? hasColorName,
    bool? isErrorMessage,
    GroupReplayEntity? replay,
  }) {
    return GroupChatEntity(
      userId: userId ?? this.userId,
      messageId: messageId ?? this.messageId,
      frameId: frameId ?? this.frameId,
      vipLevel: vipLevel ?? this.vipLevel,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      frame: frame ?? this.frame,
      groupMessage: groupMessage ?? this.groupMessage,
      groupImage: groupImage ?? this.groupImage,
      messageCreatedAt: messageCreatedAt ?? this.messageCreatedAt,
      profile: profile ?? this.profile,
      level: level ?? this.level,
      hasColorName: hasColorName ?? this.hasColorName,
      isErrorMessage: isErrorMessage ?? this.isErrorMessage,
      replay: replay ?? this.replay,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        frameId,
        messageId,
        vipLevel,
        uuid,
        name,
        frame,
        groupMessage,
        groupImage,
        messageCreatedAt,
        profile,
        level,
        hasColorName,
        replay,
        isErrorMessage
      ];
}

class GroupReplayEntity extends Equatable {
  final int? userId;
  final int? messageId;
  final int? frameId;
  final int? vipLevel;
  final String? uuid;
  final String? name;
  final String? frame;
  final String? groupMessage;
  final String? groupImage;
  final String? messageCreatedAt;
  final ProfileRoomEntity? profile;
  final LevelEntity? level;
  final bool? hasColorName;

  const GroupReplayEntity({
    this.userId,
    this.messageId,
    this.frameId,
    this.vipLevel,
    this.uuid,
    this.name,
    this.frame,
    this.groupMessage,
    this.groupImage,
    this.messageCreatedAt,
    this.profile,
    this.level,
    this.hasColorName,
  });

  @override
  List<Object?> get props => [
        userId,
        frameId,
        messageId,
        vipLevel,
        uuid,
        name,
        frame,
        groupMessage,
        groupImage,
        messageCreatedAt,
        profile,
        level,
        hasColorName,
      ];
}
