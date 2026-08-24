import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

class UnSubscribeGamesBannersUseCase extends UseCaseWithoutParams<void> {
  final BasePusherRepository _repo;
  const UnSubscribeGamesBannersUseCase(this._repo);

  @override
  ResultVoid call() async => await _repo.unsubscribeToGamesBanners();
}
