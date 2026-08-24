part of 'fetch_messages_bloc.dart';

abstract class BaseFetchMessagesEvent extends Equatable {
  const BaseFetchMessagesEvent();

  @override
  List<Object?> get props => [];
}

final class FetchMessagesEvent extends BaseFetchMessagesEvent {
  final FetchMessagesParamsUC params;
  final bool isLoading;
  final bool isFirstPage;

  const FetchMessagesEvent(
      {required this.params, this.isLoading = true, this.isFirstPage = false});
  @override
  List<Object?> get props => [params, isLoading, isFirstPage];
}

final class AddListenerEvent extends BaseFetchMessagesEvent {
  final FetchMessagesParamsUC params;
  const AddListenerEvent({required this.params});

  @override
  List<Object?> get props => [params];
}

final class RemoveListenerEvent extends BaseFetchMessagesEvent {
  final FetchMessagesParamsUC params;
  const RemoveListenerEvent({required this.params});

  @override
  List<Object?> get props => [params];
}

final class AddMessageLocalEvent extends BaseFetchMessagesEvent {
  final MessagesEntity message;
  final bool isUploadingVideo;
  final String? userId;
  const AddMessageLocalEvent(
      {required this.message, this.isUploadingVideo = false, this.userId});

  @override
  List<Object?> get props => [message, isUploadingVideo, userId];
}

final class UpdateMessageIdLocalEvent extends BaseFetchMessagesEvent {
  final String messageId;
  final MessagesEntity message;
  const UpdateMessageIdLocalEvent(
      {required this.messageId, required this.message});

  @override
  List<Object?> get props => [messageId];
}

final class CloseMessagesEvent extends BaseFetchMessagesEvent {
  const CloseMessagesEvent();
}

final class FinishUploadingVideoEvent extends BaseFetchMessagesEvent {
  final String videoId;
  final String userId;

  const FinishUploadingVideoEvent({
    required this.videoId,
    required this.userId,
  });

  @override
  List<Object?> get props => [videoId, userId];
}

final class LocalDeleteMessagesEvent extends BaseFetchMessagesEvent {
  final FetchMessagesParamsUC params;

  const LocalDeleteMessagesEvent({required this.params});
  @override
  List<Object?> get props => [params];
}

final class LocalUpdateReactMessagesEvent extends BaseFetchMessagesEvent {
  final String reactType;

  const LocalUpdateReactMessagesEvent({required this.reactType});
  @override
  List<Object?> get props => [reactType];
}
