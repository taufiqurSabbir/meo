
import 'package:general/src/features/chats/domain/repository/chats_repository.dart';
import '../../chats.dart';

class FetchGroupMessageUC extends UseCaseWithParams<List<GroupChatModel>,String>{
  final ChatsRepository _repo ;

  const FetchGroupMessageUC( this._repo);

  @override
  ResultFuture<List<GroupChatModel>> call(String? params) async {
    final result = await _repo.fetchGroupMessage(page: params);
    return result;
  }
}
