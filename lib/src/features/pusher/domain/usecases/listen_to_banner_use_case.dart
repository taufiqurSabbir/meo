
import 'package:general/src/features/messages/messages.dart';

class ListenToBannersUseCase {
  final BasePusherRepository repo;
  const ListenToBannersUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToBanners();
}
