
import 'package:general/src/features/messages/messages.dart';

class ListenToCloseZegoUseCase {
  final BasePusherRepository repo;
  const ListenToCloseZegoUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToCloseZego();
}
