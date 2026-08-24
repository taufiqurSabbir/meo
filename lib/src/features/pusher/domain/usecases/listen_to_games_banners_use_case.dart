
import 'package:general/src/features/messages/messages.dart';

class ListenToGamesBannersUseCase {
  final BasePusherRepository repo;
  const ListenToGamesBannersUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToGamesBanners();
}
