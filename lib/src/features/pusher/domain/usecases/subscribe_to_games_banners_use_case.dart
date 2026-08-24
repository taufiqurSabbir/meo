import 'package:general/src/core/index.dart';
import 'package:general/src/features/pusher/domain/repository/base_pusher_repository.dart';

class SubscribeGamesBannersUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const SubscribeGamesBannersUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.subscribeToGamesBanners();
}
