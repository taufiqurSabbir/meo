
import 'package:general/src/features/messages/messages.dart';

class ListenToLuckyGiftBannersUseCase {
  final BasePusherRepository repo;
  const ListenToLuckyGiftBannersUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToLuckyGiftBanners();
}
