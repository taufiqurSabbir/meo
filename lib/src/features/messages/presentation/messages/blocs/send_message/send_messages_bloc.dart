import 'dart:developer';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/chats/presentation/chats/bloc/manager_get_users_chat/get_users_chat_bloc.dart';
import 'package:general/src/features/messages/domain/usecases/upload_video_message_use_case.dart';
import 'package:general/src/features/messages/messages.dart';
import 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';
import 'package:video_compress/video_compress.dart';

part 'send_messages_event.dart';

part 'send_messages_state.dart';

class SendMessagesBloc extends Bloc<BaseSendMessagesEvent, SendMessagesState> {
  final SendMessageUC _sendMessageUC;
  final GetPreSignedUrlmessageVideoUseCase getPreSignedUrlUseCase;
  final UploadFileToStorageMessageVideoUseCase uploadFileToStorageUseCase;

  SendMessagesBloc(
    this._sendMessageUC,
    this.getPreSignedUrlUseCase,
    this.uploadFileToStorageUseCase,
  ) : super(
          SendMessagesState(
            message: TextEditingController(),
          ),
        ) {
    on<SendVideoMessagesEvent>(_sendVideoMessageEvent);
    on<SendMessagesEvent>(_sendMessageEvent);
    on<CompressVideoEvent>(_compressVideoEvent);
    on<GetPreSignedUrlVideoMessageEvent>((event, emit) async {
      log("============> ${event.param.duration}");

      emit(state.copyWith(
        reqState: RequestState.loading,
        duration: event.param.duration,
      ));
      log("============> ${state.duration}");

      final result = await getPreSignedUrlUseCase(event.param);
      result.fold(
        (failure) {
          emit(
            state.copyWith(
              reqState: handleErrorResponse(failure),
              message: NetworkExceptions.getErrorMessage(failure),
            ),
          );
          di<FetchMessagesBloc>().add(
            const FinishUploadingVideoEvent(videoId: '', userId: ""),
          );
        },
        (success) {
          // MessageVideoWidgetState.progressNotifier
          //     .value[MessageVideoWidgetState.currentTime] = 0.2;
          // MessageVideoWidgetState.progressNotifier.notifyListeners();
          emit(
            state.copyWith(
              backendName: success['name'],
              preSignedUrl: success['upload_url'],
            ),
          );
          add(UploadFileToStorageEvent(SendVideoParam(
            backendName: success['name'],
            preSignedUrl: success['upload_url'],
            description: event.param.description,
            video: event.param.video,
          )));
        },
      );
    });
    on<UploadFileToStorageEvent>((event, emit) async {
      final result = await uploadFileToStorageUseCase(event.param);

      result.fold(
        (failure) {
          emit(
            state.copyWith(
              reqState: handleErrorResponse(failure),
              message: NetworkExceptions.getErrorMessage(failure),
            ),
          );
          di<FetchMessagesBloc>().add(
            const FinishUploadingVideoEvent(videoId: '', userId: ""),
          );
        },
        (success) {
          di<SendMessagesBloc>().add(
            SendMessagesEvent(
              userId: state.userId,
              videoFilePath: state.backendName,
              messageId: di<ToggleAppBarBloc>().state.replay?.messageId,
            ),
          );
          emit(
            state.copyWith(
              reqState: RequestState.loaded,
            ),
          );
        },
      );
    });
    on<PickVideoEvent>((event, emit) async {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        // onError("No file selected.");
        return;
      }

      final PlatformFile pickedFile = result.files.first;
      final File videoFile = File(pickedFile.path!);

      navKey.currentState?.pushNamed(Routes.addVideoScreen,
          arguments: SendVideoParam(
              video: videoFile, isReels: false, userId: event.userId));

      // final duration = await _getVideoDuration(videoFile);
      //
      // if (duration == null || duration > 120) {
      //   Methods.showToast(event.context,
      //       isError: true, message: StringManager.largeVideo.tr());
      //   return;
      // } else {
      //   Navigator.pushNamed(event.context, Routes.addVideoScreen,
      //       arguments: SendVideoMessageParam(
      //         video: videoFile,
      //         // controller: event.controller
      //       ));
      // }

      emit(state.copyWith(
        userId: event.userId,
        videoFile: videoFile,
      ));
    });
  }

  Future<void> _sendMessageEvent(
    SendMessagesEvent event,
    Emitter<SendMessagesState> emit,
  ) async {
    emit(state.copyWith(reqState: RequestState.loading, message: ''));
    if (event.type == 'image') {
      // MessageImageWidgetState.imageProgressNotifier
      //     .value[int.parse(event.messageId ?? '-1')] = 0.1;
      // MessageImageWidgetState.imageProgressNotifier.notifyListeners();

      Methods.showToast(event.context!, isLoading: true);
    }
    Methods.printLog('jjjjjjjlllljjjjj ${event.messageId}');
    final result = await _sendMessageUC(
      MessageParameterUC(
        userId: event.userId,
        message: event.message,
        file: event.xFile,
        messageId: event.messageId,
        videoName: event.videoFilePath,
        duration: state.duration,
      ),
    );
    result.fold(
      (left) {
        emit(state.copyWith(reqState: RequestState.error));
        di<FetchMessagesBloc>().add(
          const FinishUploadingVideoEvent(videoId: '', userId: ""),
        );
      },
      (right) {
        di<FetchMessagesBloc>().add(
          const FinishUploadingVideoEvent(videoId: '', userId: ""),
        );
        if (event.isNotFriend == true) {
        } else {
          di<FetchUsersChatBloc>().add(
            UpdateDataLocally(
              chatId: right.userChatEntity.chatId,
              userChatEntity: right.userChatEntity,
            ),
          );
          di<FetchMessagesBloc>().add(
            UpdateMessageIdLocalEvent(
                messageId: '${right.messagesEntity.id}',
                message: right.messagesEntity),
          );
        }

        emit(
          state.copyWith(
            messageEntity: right.messagesEntity,
            chatEntity: right.userChatEntity,
            reqState: RequestState.loaded,
          ),
        );
      },
    );
  }

  Future<void> _compressVideoEvent(
    CompressVideoEvent event,
    Emitter<SendMessagesState> emit,
  ) async {
    final stopwatch = Stopwatch()..start(); // Track time

    VideoCompress.setLogLevel(0);
    // Subscribe to progress updates
    final subscription = VideoCompress.compressProgress$.subscribe((progress) {
      // final index = MessageVideoWidgetState.currentTime;
      // MessageVideoWidgetState.progressNotifier.value[index] =
      //     (progress / 100) / 2;
      MessageVideoWidgetState.videoProgressNotifier.notifyListeners();
    });

    int originalSize =
        await event.file.length(); // Get original file size in bytes
    log('Compression Original File Size: ${(originalSize / (1024 * 1024)).toStringAsFixed(2)} MB');

    MediaInfo? mediaInfo = await VideoCompress.compressVideo(
      event.file.path,
      quality: VideoQuality.LowQuality,
      frameRate: 15,
      includeAudio: true,
      deleteOrigin: false,
    );
    log('Compression mediaInfo is done');
    stopwatch.stop(); // Stop timer
    subscription.unsubscribe();
    if (mediaInfo != null && mediaInfo.file != null) {
      //17.91 MB
      File compressedFile = File(mediaInfo.file!.path);
      int compressedSize =
          await compressedFile.length(); // Get compressed file size in bytes
      log('Compression Compressed File Size: ${(compressedSize / (1024 * 1024)).toStringAsFixed(2)} MB');

      double reductionPercentage =
          ((originalSize - compressedSize) / originalSize) * 100;
      log('Compression Reduced Size by: ${reductionPercentage.toStringAsFixed(2)}%');
      log('Compression Time: ${stopwatch.elapsed.inSeconds}s');
      // VideoCompress.deleteAllCache();
      add(
        GetPreSignedUrlVideoMessageEvent(
          SendVideoParam(
            video: compressedFile,
            duration: event.duration,
          ),
        ),
      );
    } else {
      di<FetchMessagesBloc>().add(
        const FinishUploadingVideoEvent(videoId: '', userId: ""),
      );
    }
  }

  Future<void> _sendVideoMessageEvent(
    SendVideoMessagesEvent event,
    Emitter<SendMessagesState> emit,
  ) async {
    emit(state.copyWith(
      reqState: RequestState.loading,
      duration: event.duration,
    ));
    int index = MessageVideoWidgetState.currentTime[event.videoId] ?? 0;
    MessageVideoWidgetState.videoProgressNotifier.value[index] = 0.05;
    MessageVideoWidgetState.videoProgressNotifier.notifyListeners();
    // ********************************** CompressVideoEvent ********************************************** //
    // Commented out compression for now
    // final stopwatch = Stopwatch()..start();
    // VideoCompress.setLogLevel(0);
    // final subscription = VideoCompress.compressProgress$.subscribe((progress) {
    //   int index = MessageVideoWidgetState.currentTime[event.videoId] ?? 0;
    //   MessageVideoWidgetState.progressNotifier.value[index] =
    //       (progress / 100) / 2;
    //   MessageVideoWidgetState.progressNotifier.notifyListeners();
    // });
    // MediaInfo? mediaInfo = await VideoCompress.compressVideo(
    //   event.xFile!.path,
    //   quality: VideoQuality.LowQuality,
    //   frameRate: 15,
    //   includeAudio: true,
    //   deleteOrigin: false,
    // );
    // stopwatch.stop();
    // subscription.unsubscribe();
    // File compressedFile = mediaInfo != null && mediaInfo.file != null
    //     ? File(mediaInfo.file!.path)
    //     : event.xFile!;

    // Use original file directly without compression
    final File compressedFile = event.xFile!;

    // ********************************** GetPreSignedUrlVideoMessageEvent ********************************************** //
    final resultGetPreSignedUrlVideoMessageEvent =
        await getPreSignedUrlUseCase(SendVideoParam(
      video: compressedFile,
      duration: event.duration,
    ));

    resultGetPreSignedUrlVideoMessageEvent.fold(
      (failure) {
        emit(
          state.copyWith(
            reqState: handleErrorResponse(failure),
            message: NetworkExceptions.getErrorMessage(failure),
          ),
        );
        di<FetchMessagesBloc>().add(
          FinishUploadingVideoEvent(
              videoId: event.videoId, userId: event.userId),
        );
      },
      (success2) async {
        // ********************************** UploadFileToStorageEvent ********************************************** //
        final resultUploadFileToStorageEvent =
            await uploadFileToStorageUseCase(SendVideoParam(
          backendName: success2['name'],
          preSignedUrl: success2['upload_url'],
          description: null,
          video: compressedFile,
          videoProgressId: event.videoId,
        ));

        resultUploadFileToStorageEvent.fold(
          (failure) {
            emit(
              state.copyWith(
                reqState: handleErrorResponse(failure),
                message: NetworkExceptions.getErrorMessage(failure),
              ),
            );
            di<FetchMessagesBloc>().add(
              FinishUploadingVideoEvent(
                  videoId: event.videoId, userId: event.userId),
            );
          },
          (success) async {
            // ***************************************************** SendMessagesEvent ******************************************************//
            final result = await _sendMessageUC(
              MessageParameterUC(
                userId: event.userId,
                message: null,
                file: compressedFile,
                // original file now
                messageId: di<ToggleAppBarBloc>().state.replay?.messageId,
                videoName: success2['name'],
                duration: event.duration,
              ),
            );

            result.fold(
              (left) {
                emit(state.copyWith(reqState: RequestState.error));
                di<FetchMessagesBloc>().add(
                  FinishUploadingVideoEvent(
                      videoId: event.videoId, userId: event.userId),
                );
              },
              (right) {
                di<FetchMessagesBloc>().add(
                  FinishUploadingVideoEvent(
                      videoId: event.videoId, userId: event.userId),
                );

                di<FetchUsersChatBloc>().add(
                  UpdateDataLocally(
                    chatId: right.userChatEntity.chatId,
                    userChatEntity: right.userChatEntity,
                  ),
                );

                di<FetchMessagesBloc>().add(
                  UpdateMessageIdLocalEvent(
                      messageId: '${right.messagesEntity.id}',
                      message: right.messagesEntity),
                );

                emit(
                  state.copyWith(
                    messageEntity: right.messagesEntity,
                    chatEntity: right.userChatEntity,
                    reqState: RequestState.loaded,
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
