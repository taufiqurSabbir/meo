
import 'package:general/src/features/messages/messages.dart';

class ListenToLuckyBoxBannersUseCase {
  final BasePusherRepository repo;
  const ListenToLuckyBoxBannersUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToLuckyBoxBanners();
}
