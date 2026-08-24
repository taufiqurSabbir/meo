import 'dart:developer';
import 'dart:io';

import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';
import 'package:general/src/features/messages/presentation/messages/view/messages_page.dart';
import 'package:mime/mime.dart';

abstract class BaseMessagesRemoteDataSource {
  Future<BaseResponse<bool>> blockUnblockUser({required String userId});

  Future<BaseResponse<String>> sendChatNotification({
    required NotificationParameterUC param,
  });

  Future<MessageResponseModel> sendMessage({required MessageParameterUC param});

  Future<BaseResponse<String>> sendMessageAll(SendMessageAllPram pram);

  Future<BaseResponse<MessagesModel>> updateMessage({
    required UpdateMessageUC param,
  });

  Future<BaseResponse<String>> deleteMessage({
    required DeleteMessageParamsUC param,
  });

  Future<BaseResponse<String>> pinChatToTop({
    required PinChatToTopParamsUC param,
  });

  Future<BaseResponse<String>> removePinChatToTop({required String userId});

  Future<BaseResponse<ConversationModel>> fetchMessages({
    required FetchMessagesParamsUC param,
  });

  Future<MessagesModel> makeReact({required MakeReactParamsUC param});

  Future<void> closeChat({required int chatId});

  Future<int> onlineUser({required String userId});

  Future<Map<String, String>> getPreSignedUrl(SendVideoParam param);

  Future<int> uploadFileToStorage(
    SendVideoParam param,
  );
}

class MessagesRemoteDataSourceImp extends BaseMessagesRemoteDataSource {
  static String massagePrice = "";

  final DioFactory _dio;

  MessagesRemoteDataSourceImp(this._dio);

  @override
  Future<BaseResponse<bool>> blockUnblockUser({required userId}) async {
    final response = await _dio.get(
      EndPoints.blockUnblock(userId),
    );
    bool jsonData = response.data['data']['is_blocked'];

    return BaseResponse<bool>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData,
    );
  }

  @override
  Future<BaseResponse<String>> sendChatNotification({required param}) async {
    final response = await _dio.post(
      EndPoints.sendNotificationChat,
      data: {
        "reciver_id": param.userId,
        "content": param.body,
        "media": param.image
      },
    );

    return BaseResponse<String>.fromJson(response.data,
        fromJsonT: (json) => json['message']);
  }

  @override
  Future<BaseResponse<ConversationModel>> fetchMessages(
      {required param}) async {
    Map<String, dynamic> body = {'user_id': param.userId, "page": param.page};
    final timeZone = await Methods().getCurrentTimeZone();

    final response = await _dio.post(
      EndPoints.oneUserChat,
      headers: {'tz': timeZone},
      data: body,
    );

    return BaseResponse<ConversationModel>.fromJson(response.data,
        fromJsonT: (json) => ConversationModel.fromJson(json));
  }

  @override
  Future<MessagesModel> makeReact({required param}) async {
    Map<String, dynamic> body = {
      'message_id': param.messageId,
      'react': param.react,
    };

    final response = await _dio.post(EndPoints.makeReact, data: body);
    Methods.printLog(response.data['message'].toString());

    return MessagesModel.fromJson(response.data['message']);
  }

  @override
  Future<MessageResponseModel> sendMessage({required param}) async {
    final FormData data_;
    if (param.file != null) {
      final File file = param.file!;
      final String name = file.path.split('/').last;

      data_ = FormData.fromMap({
        "user_id": param.userId,
        "file[]": await MultipartFile.fromFile(file.path, filename: name),
        // "message_id": param.messageId,
        "video_name": param.videoName,
        "duration": param.duration,
      });
      log("============>1 $file");
    } else {
      data_ = FormData.fromMap({
        "user_id": param.userId,
        "message": param.message,
        //  "message_id": param.messageId,
        "video_name": param.videoName,
        "duration": param.duration,
      });
    }

    final timeZone = await Methods().getCurrentTimeZone();
    for (var field in data_.fields) {
      log('🟦 FIELD: ${field.key} = ${field.value}');
    }
    for (var file in data_.files) {
      log('🟧 FILE: ${file.key} = ${file.value.filename}');
    }
    final response = await _dio.post(
      EndPoints.sendMessage,
      headers: {'tz': timeZone},
      data: data_,
      onSendProgress: (sent, total) {
        Methods.printLog(
            'MessageImageWidgetState.imageProgressNotifier: ${MessageImageWidgetState.imageProgressNotifier.value}');

        if (total > 0) {
          final progress = sent / total;

          // Safely parse messageId
          final messageId = int.tryParse(param.messageId ?? '') ?? -1;

          if (messageId != -1) {
            if (progress < 1.0) {
              MessageImageWidgetState.imageProgressNotifier.value[messageId] =
                  progress;
              MessageImageWidgetState.imageProgressNotifier.notifyListeners();
            } else {
              // Optionally reset or remove after complete
              MessageImageWidgetState.imageProgressNotifier.value
                  .remove(messageId);
              MessageImageWidgetState.imageProgressNotifier.notifyListeners();
            }
          } else {
            Methods.printLog('Invalid messageId: ${param.messageId}');
          }
        }
      },
    );

    return MessageResponseModel.fromJson(response.data);
  }

  @override
  Future<BaseResponse<String>> sendMessageAll(SendMessageAllPram pram) async {
    FormData data_;
    data_ = FormData.fromMap({
      "message": pram.message,
      "type": pram.type,
      "image_url": pram.url,
      "except_ids": pram.exceptUsers,
      "users": pram.users,
    });

    final timeZone = await Methods().getCurrentTimeZone();
    final response = await _dio.post(
      EndPoints.sendMessageAll,
      headers: {'tz': timeZone},
      data: data_,
    );
    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<String>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData["data"],
    );
  }

  @override
  Future<BaseResponse<MessagesModel>> updateMessage({required param}) async {
    Map body = {
      "message_id": param.messageId,
      "message": param.message,
      "_method": 'PATCH'
    };
    final response =
        await _dio.post(EndPoints.updateMessage(param.messageId), data: body);
    Map<String, dynamic> jsonData = response.data;
    Methods.printLog(response.data.toString());
    return BaseResponse<MessagesModel>.fromJson(
      response.data,
      fromJsonT: (json) => MessagesModel.fromJson(jsonData["data"]),
    );
  }

  @override
  Future<BaseResponse<String>> deleteMessage({required param}) async {
    final formData = FormData();
    for (var i = 0; i < param.messageIds.length; i++) {
      formData.fields.add(MapEntry('id[]', param.messageIds[i].toString()));
    }
    final response = await _dio.post(EndPoints.deleteMessage(param.deleteType),
        data: formData);

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<String>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData["data"],
    );
  }

  @override
  Future<BaseResponse<String>> pinChatToTop({required param}) async {
    Map body = {
      "user_id": param.userId,
      "chat_id": param.chatId,
    };
    final response = await _dio.post(EndPoints.pinToTop, data: body);

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<String>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData["data"],
    );
  }

  @override
  Future<BaseResponse<String>> removePinChatToTop({required userId}) async {
    final response = await _dio.delete(
      EndPoints.removePinToTop(userId),
    );

    Map<String, dynamic> jsonData = response.data;

    return BaseResponse<String>.fromJson(
      response.data,
      fromJsonT: (json) => jsonData["data"],
    );
  }

  @override
  Future<void> closeChat({required chatId}) async {
    await _dio.get(
      EndPoints.closeChat,
    );
  }

  @override
  Future<int> onlineUser({required userId}) async {
    final response = await _dio.get(
      EndPoints.userOnline(userId),
    );

    Map<String, dynamic> jsonData = response.data;

    return jsonData['online'];
  }

  @override
  Future<Map<String, String>> getPreSignedUrl(SendVideoParam param) async {
    final fileName = param.video!.path
        .split('/')
        .last
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    final int fileSize = param.video!.lengthSync();

    final String fileType = lookupMimeType(param.video!.path) ?? 'unknown';

    final response = await _dio.post(
      EndPoints.generateUploadChatVideoLink,
      data: {
        "name": fileName,
        "type": fileType,
        "size": fileSize,
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to generate pre-signed URL');
    }

    return {
      'upload_url': response.data['upload_url'],
      'name': response.data['name'],
    };
  }

  @override
  Future<int> uploadFileToStorage(
    SendVideoParam param,
  ) async {
    final File reel = param.video!;
    final String fileType = lookupMimeType(reel.path) ?? 'unknown';
    final int fileSize = reel.lengthSync();
    final fileStream = reel.openRead();
    //how to log them to test the endpoint on postman

    final response = await _dio.put(
      param.preSignedUrl!,
      data: fileStream,
      options: Options(headers: {
        'Content-Type': fileType,
        'Content-Length': fileSize.toString(),
      }, method: 'PUT'),
      onSendProgress: (int sent, int total) {
        if (total > 0) {
          final progress = (sent / total * 100);
          if (progress > 50) {
            MessageVideoWidgetState.videoProgressNotifier.value[
                MessageVideoWidgetState.currentTime[param.videoProgressId] ??
                    0] = (progress / 100);

            MessageVideoWidgetState.videoProgressNotifier.notifyListeners();
          } else if (progress > 99) {
            MessageVideoWidgetState.currentTime[param.videoProgressId ?? ''] =
                -1;
          }
        }
      },
    );
    return response.statusCode ?? 500;
  }
}
