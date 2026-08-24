import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class UnSubscribeChatsUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const UnSubscribeChatsUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.unsubscribeToChats();
}
