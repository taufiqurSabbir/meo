import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';

import '../../../auth/data/model/pusher_credential_model.dart';

abstract class BasePusherRemoteDataSource {
  Future<void> initPusher(PusherCredentialModel pusherData);
  Future<void> disconnectPusher();
  Future<void> subscribeToGame();
  Future<void> unsubscribeToGame();
  Future<void> subscribeToChats();
  Future<void> unsubscribeToChats();
  Future<void> subscribeToConversation({required int chatId});
  Future<void> unsubscribeToConversation({required int chatId});
  Future<void> subscribeToCounterIndividual();
  Future<void> unsubscribeToCounterIndividual();
  Future<void> subscribeToBanners();
  Future<void> unsubscribeToBanners();

  Future<void> subscribeToLuckyBoxBanners();
  Future<void> unsubscribeToLuckyBoxBanners();

  Future<void> subscribeToGamesBanners();
  Future<void> unsubscribeToGamesBanners();

  Future<void> subscribeToLuckyGiftBanners();
  Future<void> unsubscribeToLuckyGiftBanners();

  Future<void> subscribeToYallowBanners();
  Future<void> unsubscribeToYallowBanners();

  Future<void> subscribeToGroupChat();
  Future<void> unsubscribeToGroupChat();

  Future<void> subscribeToSuperBoomBanners();
  Future<void> unsubscribeToSuperBoomBanners();

  Future<void> subscribeToCloseZego();
  Future<void> unsubscribeToCloseZego();

  /// listen to events CounterIndividual
  Stream<PusherEvent> listenToChats();
  Stream<PusherEvent> listenToGame();
  Stream<PusherEvent> listenToConversation();
  Stream<PusherEvent> listenToCounterIndividual();
  Stream<PusherEvent> listenToBanners();
  Stream<PusherEvent> listenToLuckyBoxBanners();
  Stream<PusherEvent> listenToGroupChat();
  Stream<PusherEvent> listenToGamesBanners();
  Stream<PusherEvent> listenToLuckyGiftBanners();
  Stream<PusherEvent> listenToYallowBanners();
  Stream<PusherEvent> listenToSuperBoomBanners();
  Stream<PusherEvent> listenToCloseZego();
}

class PusherRemoteDataSourceImp implements BasePusherRemoteDataSource {
  PusherRemoteDataSourceImp({required this.pusher});
  final PusherChannelsFlutter pusher;
  StreamController<PusherEvent>? _chatsController;
  StreamController<PusherEvent>? _gameController;
  StreamController<PusherEvent>? _conversationController;
  StreamController<PusherEvent>? _counterIndividualController;
  StreamController<PusherEvent>? _bannerController;
  StreamController<PusherEvent>? _bannerLuckyBoxController;
  StreamController<PusherEvent>? _groupChatController;
  StreamController<PusherEvent>? _gamesBannerController;
  StreamController<PusherEvent>? _yallowBannerController;
  StreamController<PusherEvent>? _luckyGiftBannerController;
  StreamController<PusherEvent>? _superBoomBannerController;
  StreamController<PusherEvent>? _closeZegoController;

  @override
  Future<void> initPusher(PusherCredentialModel pusherData) async {
    try {
      await pusher.init(
        apiKey: pusherData.appKey ?? '',
        cluster: pusherData.appCluster ?? '',
        authEndpoint: '${EndPoints.baseURL}/broadcasting/auth',
        onAuthorizer: (channelName, socketId, options) async {
          const url = '${EndPoints.baseURL}/broadcasting/auth';
          await http.post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/x-www-form-urlencoded',
              'Authorization': 'Bearer ${Methods.getUserToken()}',
            },
            body: 'socket_id=$socketId&channel_name=$channelName',
          );
        },
      );
      await pusher.connect();
    } on SocketException {
      return Future.delayed(
        const Duration(seconds: 10),
        () async => await initPusher(pusherData),
      );
    } catch (error) {
      Methods.printLog("Error in init pusher ===> $error");
      rethrow;
    }
  }

  @override
  Future<void> disconnectPusher() async {
    try {
      await pusher.disconnect();
    } on SocketException {
      return Future.delayed(
        const Duration(seconds: 10),
        () async => await disconnectPusher(),
      );
    } catch (error) {
      Methods.printLog("Error in disconnect pusher ===> $error");
      rethrow;
    }
  }

  @override
  Future<void> subscribeToChats() async {
    final PusherChannel? channel =
        pusher.getChannel(EndPoints.unsubcribeSubcribeChatsChannel());
    if (channel != null) {
      await unsubscribeToChats();
    }
    await pusher.subscribe(
      channelName: EndPoints.unsubcribeSubcribeChatsChannel(),
      onEvent: (event) {
        Methods.printLog("event in chats ----> $event");
        _listenToChats(event);
      },
    );
  }

  @override
  Future<void> unsubscribeToChats() async {
    await _chatsController?.close();
    await pusher.unsubscribe(
      channelName: EndPoints.unsubcribeSubcribeChatsChannel(),
    );
  }

  @override
  Future<void> unsubscribeToGame() async {
    await _gameController?.close();
    await pusher.unsubscribe(
      channelName: EndPoints.unsubcribeSubcribeChatsChannel(),
    );
  }

  @override
  Future<void> subscribeToGame() async {
    final PusherChannel? channel =
        pusher.getChannel(EndPoints.unsubcribeSubcribeGameChannel());
    if (channel != null) {
      await unsubscribeToGame();
    }
    await pusher.subscribe(
      channelName: EndPoints.unsubcribeSubcribeGameChannel(),
      onEvent: (event) {
        Methods.printLog("event in game ----> $event");
        _listenToGame(event);
      },
    );
  }

  void _listenToGame(PusherEvent event) {
    Methods.printLog("listen to game --------> ${jsonDecode(event.data)}");
    _gameController?.add(event);
  }

  @override
  Stream<PusherEvent> listenToGame() {
    _gameController?.close();
    _gameController = StreamController();
    return (_gameController ?? StreamController()).stream;
  }

  void _listenToChats(PusherEvent event) {
    Methods.printLog("listen to chats --------> ${jsonDecode(event.data)}");
    _chatsController?.add(event);
  }

  @override
  Stream<PusherEvent> listenToChats() {
    _chatsController?.close();
    _chatsController = StreamController();
    return (_chatsController ?? StreamController()).stream;
  }

  @override
  Future<void> subscribeToConversation({required chatId}) async {
    final PusherChannel? channel =
        pusher.getChannel(EndPoints.subConversationChannel('$chatId'));
    if (channel != null) {
      await unsubscribeToConversation(chatId: chatId);
    }
    await pusher.subscribe(
      channelName: EndPoints.subConversationChannel('$chatId'),
      onEvent: (event) {
        Methods.printLog("event in conversation ----> $event");
        _listenToConversation(event);
      },
    );
  }

  void _listenToConversation(PusherEvent event) {
    Methods.printLog(
        "listen to conversation --------> ${jsonDecode(event.data)}");
    _conversationController?.add(event);
  }

  @override
  Future<void> unsubscribeToConversation({required chatId}) async {
    await _conversationController?.close();
    await pusher.unsubscribe(
      channelName: EndPoints.subConversationChannel('$chatId'),
    );
  }

  @override
  Stream<PusherEvent> listenToConversation() {
    _conversationController?.close();
    _conversationController = StreamController();
    return (_conversationController ?? StreamController()).stream;
  }

  @override
  Future<void> subscribeToCounterIndividual() async {
    final PusherChannel? channel =
        pusher.getChannel(EndPoints.unreadCounterIndividualChannelName());
    if (channel != null) {
      await unsubscribeToCounterIndividual();
    }

    await pusher.subscribe(
      channelName: EndPoints.unreadCounterIndividualChannelName(),
      onEvent: (event) {
        Methods.printLog("event in counter individual ----> $event");
        _listenToCounterIndividual(event);
      },
    );
  }

  @override
  Future<void> unsubscribeToCounterIndividual() async {
    await _counterIndividualController?.close();
    await pusher.unsubscribe(
      channelName: EndPoints.unreadCounterIndividualChannelName(),
    );
  }

  void _listenToCounterIndividual(PusherEvent event) {
    Methods.printLog(
        "listen to counter individual --------> ${jsonDecode(event.data)}");
    _counterIndividualController?.add(event);
  }

  @override
  Stream<PusherEvent> listenToCounterIndividual() {
    _counterIndividualController?.close();
    _counterIndividualController = StreamController();
    return (_counterIndividualController ?? StreamController()).stream;
  }

  @override
  Future<void> subscribeToBanners() async {
    final PusherChannel? channel =
        pusher.getChannel(EndPoints.bannerChannelName);

    if (channel != null) {
      await unsubscribeToBanners();
    }
    await pusher.subscribe(
      channelName: EndPoints.bannerChannelName,
      onEvent: (event) {
        Methods.printLog("event in banner ----> $event");
        _listenToBanners(event);
      },
    );
  }

  @override
  Future<void> unsubscribeToBanners() async {
    await _bannerController?.close();
    await pusher.unsubscribe(
      channelName: EndPoints.bannerChannelName,
    );
  }

  void _listenToBanners(PusherEvent event) {
    Methods.printLog("listen to banner --------> ${jsonDecode(event.data)}");
    _bannerController?.add(event);
  }

  @override
  Stream<PusherEvent> listenToBanners() {
    _bannerController?.close();
    _bannerController = StreamController();
    return (_bannerController ?? StreamController()).stream;
  }

  /// GROUP CHAT SUBSCRIPTION
  @override
  Future<void> subscribeToGroupChat() async {
    final PusherChannel? channel = pusher.getChannel('group-chat');
    if (channel != null) {
      await unsubscribeToGroupChat();
    }
    await pusher.subscribe(
      channelName: 'group-chat',
      onEvent: (event) {
        Methods.printLog("****** event in counter individual ----> $event");
        _listenToGroupChat(event);
      },
    );
  }

  @override
  Future<void> unsubscribeToGroupChat() async {
    await _groupChatController?.close();
    await pusher.unsubscribe(
      channelName: 'group-chat',
    );
  }

  void _listenToGroupChat(PusherEvent event) {
    _groupChatController?.add(event);
  }

  @override
  Stream<PusherEvent> listenToGroupChat() {
    _groupChatController?.close();
    _groupChatController = StreamController();
    return (_groupChatController ?? StreamController()).stream;
  }

  @override
  Future<void> subscribeToLuckyBoxBanners() async {
    final PusherChannel? channel =
        pusher.getChannel(EndPoints.luckyBoxBannersChannelName);

    if (channel != null) {
      await unsubscribeToLuckyBoxBanners();
    }
    await pusher.subscribe(
      channelName: EndPoints.luckyBoxBannersChannelName,
      onEvent: (event) {
        Methods.printLog("event in lucky box banner ----> $event");
        _listenToLuckyBoxBanners(event);
      },
    );
  }

  @override
  Future<void> unsubscribeToLuckyBoxBanners() async {
    await _bannerLuckyBoxController?.close();
    await pusher.unsubscribe(
      channelName: EndPoints.luckyBoxBannersChannelName,
    );
  }

  void _listenToLuckyBoxBanners(PusherEvent event) {
    Methods.printLog(
        "listen to lucky box banner --------> ${jsonDecode(event.data)}");
    _bannerLuckyBoxController?.add(event);
  }

  @override
  Stream<PusherEvent> listenToLuckyBoxBanners() {
    _bannerLuckyBoxController?.close();
    _bannerLuckyBoxController = StreamController();
    return (_bannerLuckyBoxController ?? StreamController()).stream;
  }

  @override
  Future<void> subscribeToGamesBanners() async {
    final PusherChannel? channel =
        pusher.getChannel(EndPoints.gamesBannersChannelName);

    if (channel != null) {
      await unsubscribeToGamesBanners();
    }
    await pusher.subscribe(
      channelName: EndPoints.gamesBannersChannelName,
      onEvent: (event) {
        Methods.printLog("event in games banner ----> $event");
        _listenToGamesBanners(event);
      },
    );
  }

  @override
  Future<void> unsubscribeToGamesBanners() async {
    await _gamesBannerController?.close();
    await pusher.unsubscribe(
      channelName: EndPoints.gamesBannersChannelName,
    );
  }

  void _listenToGamesBanners(PusherEvent event) {
    Methods.printLog(
        "listen to games banner --------> ${jsonDecode(event.data)}");
    _gamesBannerController?.add(event);
  }

  @override
  Stream<PusherEvent> listenToGamesBanners() {
    _gamesBannerController?.close();
    _gamesBannerController = StreamController();
    return (_gamesBannerController ?? StreamController()).stream;
  }

  @override
  Future<void> subscribeToLuckyGiftBanners() async {
    final PusherChannel? channel =
        pusher.getChannel(EndPoints.luckyGiftBannersChannelName);

    if (channel != null) {
      await unsubscribeToLuckyGiftBanners();
    }
    await pusher.subscribe(
      channelName: EndPoints.luckyGiftBannersChannelName,
      onEvent: (event) {
        Methods.printLog("event in lucky gift banner ----> $event");
        _listenToLuckyGiftBanners(event);
      },
    );
  }

  @override
  Future<void> unsubscribeToLuckyGiftBanners() async {
    await _luckyGiftBannerController?.close();
    await pusher.unsubscribe(
      channelName: EndPoints.luckyGiftBannersChannelName,
    );
  }

  void _listenToLuckyGiftBanners(PusherEvent event) {
    Methods.printLog(
        "listen to lucky gift banner --------> ${jsonDecode(event.data)}");
    _luckyGiftBannerController?.add(event);
  }

  @override
  Stream<PusherEvent> listenToLuckyGiftBanners() {
    _luckyGiftBannerController?.close();
    _luckyGiftBannerController = StreamController();
    return (_luckyGiftBannerController ?? StreamController()).stream;
  }

  @override
  Future<void> subscribeToYallowBanners() async {
    final PusherChannel? channel =
        pusher.getChannel(EndPoints.yallowBannersChannelName);

    if (channel != null) {
      await unsubscribeToYallowBanners();
    }
    await pusher.subscribe(
      channelName: EndPoints.yallowBannersChannelName,
      onEvent: (event) {
        Methods.printLog("event in yallow banner ----> $event");
        _listenToYallowBanners(event);
      },
    );
  }

  @override
  Future<void> unsubscribeToYallowBanners() async {
    await _yallowBannerController?.close();
    await pusher.unsubscribe(
      channelName: EndPoints.yallowBannersChannelName,
    );
  }

  void _listenToYallowBanners(PusherEvent event) {
    Methods.printLog(
        "listen to yallow banner --------> ${jsonDecode(event.data)}");
    _yallowBannerController?.add(event);
  }

  @override
  Stream<PusherEvent> listenToYallowBanners() {
    _yallowBannerController?.close();
    _yallowBannerController = StreamController();
    return (_yallowBannerController ?? StreamController()).stream;
  }

  @override
  Future<void> subscribeToSuperBoomBanners() async {
    final PusherChannel? channel =
        pusher.getChannel(EndPoints.superBoomBannersChannelName);

    if (channel != null) {
      await unsubscribeToSuperBoomBanners();
    }
    await pusher.subscribe(
      channelName: EndPoints.superBoomBannersChannelName,
      onEvent: (event) {
        Methods.printLog("event in Super Boom banner ----> $event");
        _listenToSuperBoomBanners(event);
      },
    );
  }

  @override
  Future<void> unsubscribeToSuperBoomBanners() async {
    await _superBoomBannerController?.close();
    await pusher.unsubscribe(
      channelName: EndPoints.superBoomBannersChannelName,
    );
  }

  void _listenToSuperBoomBanners(PusherEvent event) {
    Methods.printLog(
        "listen to Super Boom banner --------> ${jsonDecode(event.data)}");
    _superBoomBannerController?.add(event);
  }

  @override
  Stream<PusherEvent> listenToSuperBoomBanners() {
    _superBoomBannerController?.close();
    _superBoomBannerController = StreamController();
    return (_superBoomBannerController ?? StreamController()).stream;
  }

    @override
  Future<void> subscribeToCloseZego() async {
    final PusherChannel? channel =
        pusher.getChannel(EndPoints.closeZegoChannelName);

    if (channel != null) {
      await unsubscribeToCloseZego();
    }
    await pusher.subscribe(
      channelName: EndPoints.closeZegoChannelName,
      onEvent: (event) {
        Methods.printLog("event in close zego ----> $event");
        _listenToCloseZego(event);
      },
    );
  }

  @override
  Future<void> unsubscribeToCloseZego() async {
    await _superBoomBannerController?.close();
    await pusher.unsubscribe(
      channelName: EndPoints.closeZegoChannelName,
    );
  }

  void _listenToCloseZego(PusherEvent event) {
    Methods.printLog(
        "listen to close zego --------> ${jsonDecode(event.data)}");
    _closeZegoController?.add(event);
  }

  @override
  Stream<PusherEvent> listenToCloseZego() {
    _closeZegoController?.close();
    _closeZegoController = StreamController();
    return (_closeZegoController ?? StreamController()).stream;
  }
}
