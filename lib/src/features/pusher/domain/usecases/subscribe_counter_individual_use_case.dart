import 'package:general/src/core/index.dart';
import 'package:general/src/features/pusher/domain/repository/base_pusher_repository.dart';

class SubscribeCounterIndividualUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const SubscribeCounterIndividualUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.subscribeToCounterIndividual();
}
