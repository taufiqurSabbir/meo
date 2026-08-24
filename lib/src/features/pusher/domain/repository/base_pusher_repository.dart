import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

import '../../../auth/data/model/pusher_credential_model.dart';

abstract class BasePusherRepository {
  ResultVoid initPusher(PusherCredentialModel pusherData);
  ResultVoid disconnectPusher();
  ResultVoid subscribeToChats();
  ResultVoid subscribeToGame();
  ResultVoid unsubscribeToGame();
  ResultVoid unsubscribeToChats();
  Stream<PusherEvent> listenToChats();
  Stream<PusherEvent> listenToGame();
  ResultVoid subscribeToConversation({required int chatId});
  ResultVoid unsubscribeToConversation({required int chatId});
  Stream<PusherEvent> listenToConversation();
  ResultVoid subscribeToCounterIndividual();
  ResultVoid unsubscribeToCounterIndividual();
  Stream<PusherEvent> listenToCounterIndividual();
  ResultVoid subscribeToBanners();
  ResultVoid unsubscribeToBanners();
  Stream<PusherEvent> listenToBanners();

  ResultVoid subscribeToGroupChat();
  ResultVoid unsubscribeToGroupChat();
  Stream<PusherEvent> listenToGroupChat();

  ResultVoid subscribeToLuckyBoxBanners();
  ResultVoid unsubscribeToLuckyBoxBanners();
  Stream<PusherEvent> listenToLuckyBoxBanners();

  ResultVoid subscribeToGamesBanners();
  ResultVoid unsubscribeToGamesBanners();
  Stream<PusherEvent> listenToGamesBanners();

  ResultVoid subscribeToLuckyGiftBanners();
  ResultVoid unsubscribeToLuckyGiftBanners();
  Stream<PusherEvent> listenToLuckyGiftBanners();

  ResultVoid subscribeToYallowBanners();
  ResultVoid unsubscribeToYallowBanners();
  Stream<PusherEvent> listenToYallowBanners();

  ResultVoid subscribeToSuperBoomBanners();
  ResultVoid unsubscribeToSuperBoomBanners();
  Stream<PusherEvent> listenToSuperBoomBanners();


  ResultVoid subscribeToCloseZego();
  ResultVoid unsubscribeToCloseZego();
  Stream<PusherEvent> listenToCloseZego();
}
