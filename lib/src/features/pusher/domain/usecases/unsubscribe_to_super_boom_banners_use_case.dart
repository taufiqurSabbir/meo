import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class UnSubscribeSuperBoomBannersUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const UnSubscribeSuperBoomBannersUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.unsubscribeToSuperBoomBanners();
}
