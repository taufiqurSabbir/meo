import 'package:general/src/features/chats/domain/repository/chats_repository.dart';
import '../../chats.dart';

class SendGroupMassageUC extends UseCaseWithParams<BaseResponse<GroupChatModel>,GroupMessageParameter>{
  final ChatsRepository _repo;

  const SendGroupMassageUC( this._repo);

  @override
  ResultFuture<BaseResponse<GroupChatModel>> call(params) async {
    final result = await _repo.sendGroupMessage(massage: params.mesaage,messageId: params.messageId,  url: params.url);
    return result;
  }
}
