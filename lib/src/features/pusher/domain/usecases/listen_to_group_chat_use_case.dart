
import 'package:general/src/features/messages/messages.dart';

class ListenToGroupChatUseCase {
  final BasePusherRepository repo;
  const ListenToGroupChatUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToGroupChat();
}
