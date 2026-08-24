import 'package:general/src/core/index.dart';
import 'package:general/src/features/pusher/domain/repository/base_pusher_repository.dart';

class SubscribeLuckyBoxBannersUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const SubscribeLuckyBoxBannersUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.subscribeToLuckyBoxBanners();
}
