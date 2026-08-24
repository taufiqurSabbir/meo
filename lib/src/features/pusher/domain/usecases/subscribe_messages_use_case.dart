import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class SubscribeMessagesUseCase extends UseCaseWithParams<void, int> {
  final BasePusherRepository _repo;
  const SubscribeMessagesUseCase(this._repo);

  @override
  ResultVoid call(params) async => await _repo.subscribeToConversation(chatId: params);
}
