import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class UnSubscribeCloseZegoUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const UnSubscribeCloseZegoUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.unsubscribeToCloseZego();
}
