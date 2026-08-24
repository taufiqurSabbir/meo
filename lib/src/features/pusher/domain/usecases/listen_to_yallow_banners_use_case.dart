
import 'package:general/src/features/messages/messages.dart';

class ListenToYallowBannersUseCase {
  final BasePusherRepository repo;
  const ListenToYallowBannersUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToYallowBanners();
}
