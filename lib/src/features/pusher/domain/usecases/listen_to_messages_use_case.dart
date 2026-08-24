
import 'package:general/src/features/messages/messages.dart';

class ListenToMessagesUseCase {
  final BasePusherRepository repo;
  const ListenToMessagesUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToConversation();
}
