
import 'package:general/src/features/messages/messages.dart';

class ListenToGameUseCase {
  final BasePusherRepository repo;
  const ListenToGameUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToGame();
}
