part of 'send_messages_bloc.dart';

class SendMessagesState extends Equatable {
  final MessagesEntity? messageEntity;
  final UserChatEntity? chatEntity;
  final RequestState reqState;
  final TextEditingController message;
  final String? backendName;
  final String? preSignedUrl;
  final String userId;
  final String? duration;
  final File? videoFile;

  const SendMessagesState({
    this.messageEntity,
    this.chatEntity,
    this.reqState = RequestState.idle,
    required this.message,
    this.backendName,
    this.preSignedUrl,
    this.userId = '',
    this.duration = '',
    this.videoFile,
  });

  SendMessagesState copyWith({
    RequestState? reqState,
    MessagesEntity? messageEntity,
    UserChatEntity? chatEntity,
    String? message,
    String? backendName,
    String? preSignedUrl,
    String? userId,
    String? duration,
    File? videoFile,
  }) {
    return SendMessagesState(
      messageEntity: messageEntity ?? this.messageEntity,
      reqState: reqState ?? this.reqState,
      chatEntity: chatEntity ?? this.chatEntity,
      message: this.message.copyWith(text: message),
      backendName: backendName ?? this.backendName,
      preSignedUrl: preSignedUrl ?? this.preSignedUrl,
      userId: userId ?? this.userId,
      duration: duration ?? this.duration,
      videoFile: videoFile ?? this.videoFile,
    );
  }

  @override
  List<Object?> get props => [
        reqState,
        messageEntity,
        chatEntity,
        message,
        backendName ?? '',
        preSignedUrl ?? '',
        userId,
        duration,
        videoFile,
      ];
}
