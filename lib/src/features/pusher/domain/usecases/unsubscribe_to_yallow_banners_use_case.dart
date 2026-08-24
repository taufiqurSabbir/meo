import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class UnSubscribeYallowBannersUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const UnSubscribeYallowBannersUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.unsubscribeToYallowBanners();
}
