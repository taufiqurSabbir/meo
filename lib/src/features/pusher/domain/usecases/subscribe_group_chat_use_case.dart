
import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class SubscribeGroupChatUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const SubscribeGroupChatUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.subscribeToGroupChat();
}
