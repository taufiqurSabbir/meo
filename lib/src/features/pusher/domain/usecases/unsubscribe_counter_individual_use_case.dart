import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class UnSubscribeCounterIndividualUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const UnSubscribeCounterIndividualUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.unsubscribeToCounterIndividual();
}
