part of 'send_messages_bloc.dart';

abstract class BaseSendMessagesEvent extends Equatable {
  const BaseSendMessagesEvent();

  @override
  List<Object?> get props => [];
}

final class SendMessagesEvent extends BaseSendMessagesEvent {
  final String userId;
  final String? messageId;
  final String? message;
  final File? xFile;
  final bool? isNotFriend;
  final String? videoFilePath;
  final String? duration;
  final String? type;
  final BuildContext? context;

  const SendMessagesEvent({
    required this.userId,
    required this.messageId,
    this.context,
    this.message,
    this.duration,
    this.xFile,
    this.isNotFriend,
    this.videoFilePath,
    this.type,
  });

  @override
  List<Object?> get props =>
      [
        userId,
        isNotFriend,
        messageId,
        context,
        message,
        xFile,
        type,
        videoFilePath,
        duration
      ];
}

final class SendVideoMessagesEvent extends BaseSendMessagesEvent {
  final File? xFile;
  final String? duration;
  final String userId;
  final String videoId;

  const SendVideoMessagesEvent({
    this.duration,
    required this.videoId,
    this.xFile,
    required this.userId,
  });

  @override
  List<Object?> get props => [userId, xFile, videoId, duration];
}

////
final class CompressVideoEvent extends BaseSendMessagesEvent {
  final File file;
  final String duration;

  const CompressVideoEvent({
    required this.file,
    required this.duration,
  });

  @override
  List<Object?> get props => [file, duration];
}

class GetPreSignedUrlVideoMessageEvent extends BaseSendMessagesEvent {
  final SendVideoParam param;

  const GetPreSignedUrlVideoMessageEvent(this.param);

  @override
  List<Object?> get props => [param];
}

class UploadFileToStorageEvent extends BaseSendMessagesEvent {
  final SendVideoParam param;

  const UploadFileToStorageEvent(this.param);

  @override
  List<Object?> get props => [param];
}

class PickVideoEvent extends BaseSendMessagesEvent {
  final BuildContext context;
  final String userId;

// final CachedVideoPlayerController controller;
// final SendVideoMessageParam param;
  const PickVideoEvent(this.context, this.userId
      //  this.controller
      );

  @override
  List<Object?> get props =>
      [
        context, userId
        //controller
      ];
}
