import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';


class UnSubscribeGroupChatUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const UnSubscribeGroupChatUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.unsubscribeToGroupChat();
}
