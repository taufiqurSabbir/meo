import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

import '../../../auth/data/model/pusher_credential_model.dart';

class PusherRepositoryImp implements BasePusherRepository {
  final BasePusherRemoteDataSource _repo;
  PusherRepositoryImp(this._repo);

  @override
  ResultVoid initPusher(PusherCredentialModel pusherData) async =>
      execute<void>(() => _repo.initPusher(pusherData));

  @override
  ResultVoid disconnectPusher() async =>
      execute<void>(() => _repo.disconnectPusher());

  @override
  ResultVoid subscribeToGame() async => execute<void>(
        () => _repo.subscribeToGame(),
      );
  @override
  ResultVoid unsubscribeToGame() async =>
      execute<void>(() => _repo.unsubscribeToGame());

  @override
  Stream<PusherEvent> listenToGame() => _repo.listenToGame();

  @override
  ResultVoid subscribeToChats() async => execute<void>(
        () => _repo.subscribeToChats(),
      );

  @override
  ResultVoid unsubscribeToChats() async =>
      execute<void>(() => _repo.unsubscribeToChats());

  @override
  Stream<PusherEvent> listenToChats() => _repo.listenToChats();

  @override
  ResultVoid subscribeToConversation({required chatId}) =>
      execute<void>(() => _repo.subscribeToConversation(chatId: chatId));

  @override
  ResultVoid unsubscribeToConversation({required int chatId}) =>
      execute<void>(() => _repo.unsubscribeToConversation(chatId: chatId));

  @override
  Stream<PusherEvent> listenToConversation() => _repo.listenToConversation();

  @override
  ResultVoid subscribeToCounterIndividual() async => execute<void>(
        () => _repo.subscribeToCounterIndividual(),
      );

  @override
  ResultVoid unsubscribeToCounterIndividual() async =>
      execute<void>(() => _repo.unsubscribeToCounterIndividual());

  @override
  Stream<PusherEvent> listenToCounterIndividual() =>
      _repo.listenToCounterIndividual();

  @override
  ResultVoid subscribeToBanners() async => execute<void>(
        () => _repo.subscribeToBanners(),
      );

  @override
  ResultVoid unsubscribeToBanners() async =>
      execute<void>(() => _repo.unsubscribeToBanners());

  @override
  Stream<PusherEvent> listenToBanners() => _repo.listenToBanners();

  @override
  ResultVoid subscribeToGroupChat() async => execute<void>(
        () => _repo.subscribeToGroupChat(),
      );

  @override
  ResultVoid unsubscribeToGroupChat() async =>
      execute<void>(() => _repo.unsubscribeToGroupChat());

  @override
  Stream<PusherEvent> listenToGroupChat() => _repo.listenToGroupChat();

  @override
  ResultVoid subscribeToLuckyBoxBanners() async => execute<void>(
        () => _repo.subscribeToLuckyBoxBanners(),
      );

  @override
  ResultVoid unsubscribeToLuckyBoxBanners() async =>
      execute<void>(() => _repo.unsubscribeToLuckyBoxBanners());

  @override
  Stream<PusherEvent> listenToLuckyBoxBanners() =>
      _repo.listenToLuckyBoxBanners();

  @override
  ResultVoid subscribeToGamesBanners() async => execute<void>(
        () => _repo.subscribeToGamesBanners(),
      );

  @override
  ResultVoid unsubscribeToGamesBanners() async =>
      execute<void>(() => _repo.unsubscribeToGamesBanners());

  @override
  Stream<PusherEvent> listenToGamesBanners() => _repo.listenToGamesBanners();

  @override
  ResultVoid subscribeToLuckyGiftBanners() async => execute<void>(
        () => _repo.subscribeToLuckyGiftBanners(),
      );

  @override
  ResultVoid unsubscribeToLuckyGiftBanners() async =>
      execute<void>(() => _repo.unsubscribeToLuckyGiftBanners());

  @override
  Stream<PusherEvent> listenToLuckyGiftBanners() =>
      _repo.listenToLuckyGiftBanners();

  @override
  ResultVoid subscribeToYallowBanners() async => execute<void>(
        () => _repo.subscribeToYallowBanners(),
      );

  @override
  ResultVoid unsubscribeToYallowBanners() async =>
      execute<void>(() => _repo.unsubscribeToYallowBanners());

  @override
  Stream<PusherEvent> listenToYallowBanners() => _repo.listenToYallowBanners();

  @override
  ResultVoid subscribeToSuperBoomBanners() async => execute<void>(
        () => _repo.subscribeToSuperBoomBanners(),
      );

  @override
  ResultVoid unsubscribeToSuperBoomBanners() async =>
      execute<void>(() => _repo.unsubscribeToSuperBoomBanners());

  @override
  Stream<PusherEvent> listenToSuperBoomBanners() => _repo.listenToSuperBoomBanners();

    @override
  ResultVoid subscribeToCloseZego() async => execute<void>(
        () => _repo.subscribeToCloseZego(),
      );

  @override
  ResultVoid unsubscribeToCloseZego() async =>
      execute<void>(() => _repo.unsubscribeToCloseZego());

  @override
  Stream<PusherEvent> listenToCloseZego() => _repo.listenToCloseZego();
}
