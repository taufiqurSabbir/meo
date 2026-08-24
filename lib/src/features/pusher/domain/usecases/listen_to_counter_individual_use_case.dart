
import 'package:general/src/features/messages/messages.dart';

class ListenToCounterIndividualUseCase {
  final BasePusherRepository repo;
  const ListenToCounterIndividualUseCase(this.repo);

  Stream<PusherEvent> call() => repo.listenToCounterIndividual();
}
