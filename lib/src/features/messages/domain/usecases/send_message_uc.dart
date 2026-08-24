import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class SendMessageUC
    extends UseCaseWithParams<MessageResponseModel, MessageParameterUC> {
  final BaseMessagesRepository _repo;

  const SendMessageUC(this._repo);

  @override
  ResultFuture<MessageResponseModel> call(params) async {
    final result = await _repo.sendMessage(pram: params);
    return result;
  }
}
