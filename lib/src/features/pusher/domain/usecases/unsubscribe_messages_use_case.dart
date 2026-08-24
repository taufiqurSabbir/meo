import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class UnSubscribeMessagesUseCase extends UseCaseWithParams<void , int> {
  final BasePusherRepository _repo;
  const UnSubscribeMessagesUseCase(this._repo);

  @override
  ResultVoid call(params) async => await _repo.unsubscribeToConversation(chatId: params);
}
