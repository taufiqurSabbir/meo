import 'package:general/src/features/chats/chats.dart';

abstract class ChatsRemoteDataSource {
  Future<BaseResponse<List<SystemAndOfficialMessagesModel>>> getSystemMessage(SystemOfficialParam params);
  Future<BaseResponse<GroupChatModel>> sendGroupMessage(
      {required String massage, String? messageId, String? url});
  Future<List<GroupChatModel>> fetchGroupMessage({required String? page});
  Future<BaseResponse<UserAllChatModel>> fetchChats(int? page);
  Future<UserAllChatRequestModel> fetchChatsRequest();
  Future<BaseResponse<DeleteChatModel>> deleteChat({required int userId});
}

class ChatsRemoteDataSourceImp extends ChatsRemoteDataSource {
  static String massagePrice = "";

  final DioFactory _dio;
  ChatsRemoteDataSourceImp(this._dio);

  @override
  Future<BaseResponse<List<SystemAndOfficialMessagesModel>>> getSystemMessage(SystemOfficialParam params) async {
    final timeZone = await Methods().getCurrentTimeZone();
    final response =
        await _dio.get(EndPoints.fetchAppMessages(params.type,params.page), headers: {'tz': timeZone});
    Map<String, dynamic> jsonData = response.data;
    return BaseResponse.fromJson(
      response.data,
      fromJsonT: (json) => (json as List<dynamic>)
          .map((element) => SystemAndOfficialMessagesModel.fromJson(element))
          .toList(),
    );

  }

  @override
  Future<BaseResponse<GroupChatModel>> sendGroupMessage(
      {required String massage, String? messageId, String? url}) async {
    FormData formData;
    if (url != null && massage.isNotEmpty) {
      formData = FormData.fromMap(
          {"text": massage, "image_url": url, "message_type": "reel"});
    } else if (url != null && massage.isEmpty) {
      formData = FormData.fromMap({
        "text": massage,
        "image_url": url,
      });
    } else {
      formData = FormData.fromMap({
        "text": massage,
        "message_id": messageId,
      });
    }
    final response =
        await _dio.post(EndPoints.sendGroupMessage, data: formData);
    return BaseResponse<GroupChatModel>.fromJson(
      response.data,
      fromJsonT: (json) {
        return GroupChatModel.fromJson(json);
      },
    );
  }

  @override
  Future<List<GroupChatModel>> fetchGroupMessage(
      {required String? page}) async {
    final response = page == null
        ? await _dio.get(
            EndPoints.fetchGroupMessage,
          )
        : await _dio.get(
            "${EndPoints.fetchGroupMessage}?page=$page",
          );

    Map<String, dynamic> jsonData = response.data;
    ChatsRemoteDataSourceImp.massagePrice = jsonData['price_message'];
    List<GroupChatModel> relation = List<GroupChatModel>.from(
        (jsonData["data"] as List).map((e) => GroupChatModel.fromJson(e)));

    return relation;
  }

  @override
  Future<BaseResponse<UserAllChatModel>> fetchChats(int? page) async {
    final timeZone = await Methods().getCurrentTimeZone();

    final response = await _dio.get(EndPoints.oneUserChat,
        headers: {'tz': timeZone}, queryParameters: {'page': page ?? ''});
 //   Map<String, dynamic> result_ = response.data;
    return BaseResponse<UserAllChatModel>.fromJson(
      response.data,
      fromJsonT: (json) => UserAllChatModel.fromJson(json),
    );
  }

  @override
  Future<UserAllChatRequestModel> fetchChatsRequest() async {
    final timeZone = await Methods().getCurrentTimeZone();

    final response =
        await _dio.get(EndPoints.oneUserChatRequest, headers: {'tz': timeZone});
    Map<String, dynamic> result_ = response.data;
    return UserAllChatRequestModel.fromJson(
      result_['data'],
    );
  }

  @override
  Future<BaseResponse<DeleteChatModel>> deleteChat(
      {required int userId}) async {
    final response = await _dio.delete(
      EndPoints.deleteChat(userId),
    );

    return BaseResponse<DeleteChatModel>.fromJson(
      response.data,
      fromJsonT: (json) => DeleteChatModel.fromJson(response.data),
    );
  }
}
