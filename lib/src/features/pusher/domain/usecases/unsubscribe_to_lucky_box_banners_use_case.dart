import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class UnSubscribeLuckyBoxBannersUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const UnSubscribeLuckyBoxBannersUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.unsubscribeToLuckyBoxBanners();
}
