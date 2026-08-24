
import 'package:general/src/features/messages/messages.dart';

class ListenToChatsUseCase {
  final BasePusherRepository repo;
  const ListenToChatsUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToChats();
}
