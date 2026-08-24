
import 'package:general/src/features/messages/messages.dart';

class ListenToSuperBoomBannersUseCase {
  final BasePusherRepository repo;
  const ListenToSuperBoomBannersUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToSuperBoomBanners();
}
