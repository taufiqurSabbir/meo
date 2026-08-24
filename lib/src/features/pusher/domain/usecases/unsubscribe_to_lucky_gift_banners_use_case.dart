import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class UnSubscribeLuckyGiftBannersUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const UnSubscribeLuckyGiftBannersUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.unsubscribeToLuckyGiftBanners();
}
