import 'dart:async';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:path_provider/path_provider.dart';

@pragma('vm:entry-point')
Future<void> handleBackgroundMessage(RemoteMessage remoteMessage) async {
  await Firebase.initializeApp();
  await NotificationService().initialize();
  final message = RemoteNotificationModel.fromJson(remoteMessage.data);
  NotificationService().openMessageHandler(message);
}

class NotificationService {
  NotificationService._internal();

  static final NotificationService _notificationService =
      NotificationService._internal();

  factory NotificationService() => _notificationService;

  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin localNotification =
      FlutterLocalNotificationsPlugin();
  final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;

  final AndroidNotificationChannel _androidChannel =
      const AndroidNotificationChannel(
    'LUMIO VOICE CHAT',
    'LUMIO VOICE CHAT',
    description:
        "This 'LUMIO VOICE CHAT' channel is used for important notifications.",
    importance: Importance.high,
    playSound: true,
  );

  String? _lastNotificationHash;

  String _generateHash({
    required String? title,
    required String? body,
    required Map<String, dynamic> data,
  }) {
    final buffer = StringBuffer();

    buffer.writeln(title?.trim().toLowerCase() ?? '');
    buffer.writeln(body?.trim().toLowerCase() ?? '');

    const importantKeys = ['type', 'id', 'timestamp', 'message_id'];

    for (final key in importantKeys) {
      final value = data[key];
      if (value != null) {
        buffer.writeln('$key:${value.toString().trim().toLowerCase()}');
      }
    }

    final input = buffer.toString();
    return _hash(input);
  }

  String _hash(String input) {
    int hash = 17;
    for (int i = 0; i < input.length; i++) {
      hash = 37 * hash + input.codeUnitAt(i);
    }
    return hash.toRadixString(16);
  }

  @pragma('vm:entry-point')
  Future<void> openMessageHandler(RemoteNotificationModel message) async {
    String? type = message.type;

    if (type == null) {
      if (message.channelId != null &&
          message.userName != null &&
          message.toUserId != null) {
        type = notificationKeySystemMsg;
      }
    }

    Methods.printLog(
        "📩 Push Notification Received ${message.toJson()} with type: $type");
    switch (type) {
      case notificationKeyVisitProfile:
        navKey.currentState!.pushNamed(Routes.friendFollowing, arguments: 3);
        break;

      case notificationKeyFollow:
        navKey.currentState!.pushNamed(Routes.friendFollowing, arguments: 1);
        break;

      case notificationKeyFamily:
        navKey.currentState!
            .pushNamed(Routes.familyScreen, arguments: message.familyId);
        break;
      case notificationKeySystemMsg:
        navKey.currentState!.pushNamed(Routes.systemMessageScreen);
        break;

      case notificationKeyRequestJoinFamily:
        navKey.currentState!
            .pushNamed(Routes.familyRequests, arguments: message.familyId);
        break;

      case acceptJoinToFamily:
        navKey.currentState!
            .pushNamed(Routes.familyScreen, arguments: message.familyId);
        break;
      case notificationKeyVips:
        // di<VipCenterBloc>().add(const GetVipCenterEvent());
        navKey.currentState!.pushNamed(
          Routes.vipPage,
        );
        break;
      case notificationKeyFamilyLevelUpgrade:
        navKey.currentState!
            .pushNamed(Routes.familyScreen, arguments: message.familyId);
      case "ban-user":
        Navigator.pushNamedAndRemoveUntil(
          navKey.currentContext!, Routes.login,
          (route) => false, // This removes all previous routes
        );

        break;
    }
  }

  Future<void> initLocalNotification() async {
    const android = AndroidInitializationSettings("@mipmap/ic_launcher");
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: android, iOS: ios);

    Methods.printLog("🔧 Initializing local notifications...");

    await localNotification.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        Methods.printLog(
            "📨 Local notification tapped. Payload: ${response.payload}");
        try {
          final message =
              RemoteNotificationModel.fromJson(jsonDecode(response.payload!));
          openMessageHandler(message);
        } catch (e) {
          Methods.printLog("❌ Failed to parse local notification payload: $e");
        }
      },
    );

    await localNotification
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);

    Methods.printLog(
        "✅ Local notification channel '${_androidChannel.id}' created.");
  }

  Future<void> initPushNotification() async {
    Methods.printLog("🔧 Initializing push notifications...");

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        Methods.printLog("📩 App opened from terminated state via push.");
        Methods.printLog("📦 Initial message data: ${message.data}");

        Future.delayed(const Duration(seconds: 4), () {
          openMessageHandler(RemoteNotificationModel.fromJson(message.data));
        });

        final notifTitle = message.notification?.title?.trim();
        final dataTitle = message.data['title']?.toString().trim();
        final title = notifTitle?.isNotEmpty == true ? notifTitle : dataTitle;

        Methods.printLog("📌 Initial notification title: $title");
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      Methods.printLog("🟡 App opened from background via push.");
      Methods.printLog("📦 onMessageOpenedApp data: ${message.data}");

      openMessageHandler(RemoteNotificationModel.fromJson(message.data));
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      Methods.printLog(
          "📥 Foreground push received. Raw data: ${message.data}");

/*
  final notificationTitle = message.notification?.title?.trim();
  final dataTitle = message.data['title']?.toString().trim();
  final title = notificationTitle?.isNotEmpty == true ? notificationTitle : dataTitle;
*/
      Methods.printLog("🔔 Push title: ${message.notification}");

      _showLocalNotification(message, message.data);
    });

    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
    Methods.printLog("✅ Background message handler registered.");
  }

  Future<void> _showLocalNotification(
    RemoteMessage message,
    Map<String, dynamic> data,
  ) async {
    try {
      final notifTitle = message.notification?.title?.trim();
      final dataTitle = message.data['title']?.toString().trim();
      final title = (notifTitle != null && notifTitle.isNotEmpty)
          ? notifTitle
          : dataTitle;

      final notifBody = message.notification?.body?.trim();
      final dataBody = message.data['body']?.toString().trim();
      final body =
          (notifBody != null && notifBody.isNotEmpty) ? notifBody : dataBody;

      if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
        Methods.printLog("⛔ Skipping notification: no title or body found");
        return;
      }

      final currentHash = _generateHash(title: title, body: body, data: data);
      if (_lastNotificationHash == currentHash) {
        Methods.printLog("⛔ Duplicate notification skipped");
        return;
      }

      _lastNotificationHash = currentHash;

      final notificationId =
          DateTime.now().millisecondsSinceEpoch.remainder(100000);

      final notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      Methods.printLog(
          "✅ Showing notification: ID=$notificationId, Title=$title, Body=$body, data=$data");

      await localNotification.show(
        notificationId,
        title,
        body,
        notificationDetails,
        payload: jsonEncode(data),
      );
      final RemoteNotificationModel messageModel =
          RemoteNotificationModel.fromJson(message.data);
      openMessageHandler(messageModel);
    } catch (error) {
      if (kDebugMode) {
        Methods.printLog('❌ Error showing notification: $error');
      }
    }
  }

  Future<void> initialize() async {
    NotificationSettings settings = await firebaseMessaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    await firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      Methods.printLog('✅ User granted notification permission');
    } else {
      Methods.printLog('❌ User declined or has not accepted permission');
    }

    NotificationService.getToken();

    await initLocalNotification();
    await initPushNotification();
  }

  static void getToken() async {
    try {
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      Methods.printLog("🔑 FCM Token: $fcmToken");
    } catch (e) {
      Methods.printLog("❌ Error retrieving token: $e");
    }
  }

  Future<void> showProgressNotification(int progress) async {
    await NotificationService().flutterLocalNotificationsPlugin.show(
          122, // Notification ID
          'File Upload',
          'Uploading file: $progress%',
          NotificationDetails(
            android: AndroidNotificationDetails(
              'Lumio Voice Chat',
              'Lumio Voice Chat',
              channelDescription: 'Shows upload progress',
              importance: Importance.high,
              priority: Priority.high,
              onlyAlertOnce: true,
              // Ensures no repeated sounds
              showProgress: true,
              // Enables progress bar
              maxProgress: 100,
              // Maximum progress value
              progress: progress,
              // Current progress value
              ongoing: true, // Keeps the notification active
            ),
          ),
        );
  }

  Future<void> cancelProgressNotification() async {
    await NotificationService().flutterLocalNotificationsPlugin.cancel(122);
  }

  Future<String> downloadAndSaveImage(String imageUrlmain) async {
    bool isFullUrl =
        imageUrlmain.contains('http') || imageUrlmain.contains('https');
    String imageUrl =
        isFullUrl ? imageUrlmain : EndPoints.getImage(imageUrlmain);
    //HttpClient httpClient = HttpClient();
    Uri uri = Uri.parse(imageUrl);
    //HttpClientRequest request = await httpClient.getUrl(uri);
    //HttpClientResponse response = await request.close();
    // List<int> bytes = await consolidateHttpClientResponseBytes(response);

    String tempDir = (await getTemporaryDirectory()).path;
    String filePath = '$tempDir/${uri.pathSegments.last}';

    // File file = File(filePath);

    return filePath;
  }
}
Future<void> showProgressNotification(int progress) async {
  await NotificationService().flutterLocalNotificationsPlugin.show(
    122, // Notification ID
    'File Upload',
    'Uploading file: $progress%',
    NotificationDetails(
      android: AndroidNotificationDetails(
        'LUMIO VOICE CHAT',
        'LUMIO VOICE CHAT',
        channelDescription: 'Shows upload progress',
        importance: Importance.high,
        priority: Priority.high,
        onlyAlertOnce: true,
        // Ensures no repeated sounds
        showProgress: true,
        // Enables progress bar
        maxProgress: 100,
        // Maximum progress value
        progress: progress,
        // Current progress value
        ongoing: true, // Keeps the notification active
      ),
    ),
  );
}

Future<void> cancelProgressNotification() async {
  await NotificationService()
      .flutterLocalNotificationsPlugin
      .cancel(122); // Cancels the notification
}
class RemoteNotificationModel {
  final String? type;
  final String? title;
  final String? body;
  final String? channelId;
  final String? userName;
  final String? toUserId;
  final String? bookingId;
  final String? giftId;
  final String? imageUrl;
  final String? messageId;
  final String? timestamp;
  final String? familyId;
  final String? name;
  final String? image;
  final String? userId;
  final bool? hasColorName;

  RemoteNotificationModel({
    this.type,
    this.title,
    this.body,
    this.channelId,
    this.userName,
    this.toUserId,
    this.bookingId,
    this.giftId,
    this.imageUrl,
    this.messageId,
    this.timestamp,
    this.familyId,
    this.name,
    this.image,
    this.userId,
    this.hasColorName,
  });

  factory RemoteNotificationModel.fromJson(Map<String, dynamic> json) {
    final userJson = (json['user'] is Map<String, dynamic>)
        ? json['user'] as Map<String, dynamic>
        : {
            'name': '',
            'image': '',
            'user_id': '',
            'has_color_name': false,
          };
    Methods.printLog('RemoteNotificationModel $json');
    return RemoteNotificationModel(
      type: json['message-type'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      channelId: json['channelId'] ?? json['channel_id'] ?? '',
      userName: json['userName'] ?? json['user_name'] ?? '',
      toUserId: json['toUserId'] ?? json['to_user_id'] ?? '',
      bookingId: json['bookingId'] ?? json['booking_id'] ?? '',
      giftId: json['giftId'] ?? json['gift_id'] ?? '',
      imageUrl: json['imageUrl'] ?? json['image_url'] ?? '',
      messageId: json['message_id'] ?? '',
      timestamp: json['timestamp'] ?? '',
      familyId: json['family_id'] ?? '',
      name: userJson['name'] ?? '',
      image: userJson['image'] ?? '',
      userId: userJson['user_id']?.toString(),
      hasColorName: userJson['has_color_name'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'title': title,
      'body': body,
      'channelId': channelId,
      'userName': userName,
      'toUserId': toUserId,
      'bookingId': bookingId,
      'giftId': giftId,
      'imageUrl': imageUrl,
      'message_id': messageId,
      'timestamp': timestamp,
    };
  }
}

const String notificationChatPayload = 'chat-payload';
const String acceptJoinToFamily = 'accept-user-family';
const String notificationKeyBuyItemPayload = 'buyItem_payload';
const String notificationKeyChargeCoinPayload = 'chargeCoin-payload';
const String notificationKeyJoinFamily = 'joinFamily-payload';
const String notificationKeyLikeReel = 'like_reel';
const String notificationKeyEnterRoom = 'enter-room';
const String notificationKeyMallSend = 'mall-send';
const String notificationKeygroupChat = 'send-notifaction';
const String notificationKeyVisitProfile = 'visit-profile';
const String notificationKeyFollow = 'follow';
const String notificationKeyFollowBack = 'followBack';
const String notificationKeyFamily = 'family';
const String notificationKeySystemMsg = 'system-msg';
const String notificationKeyRequestJoinFamily = 'request-join-family';
const String notificationKeyVips = 'vips';
const String notificationKeyFamilyLevelUpgrade = 'family-level-upgrade';
const String notificationKeyWareVip = 'ware-vip';
const String notificationKeyAchieveTargetMonthly = 'achieve-target-monthly';
const String notificationKeyRealComment = 'real-comment';
const String notificationKeyAcceptAgencyApp = 'accept-agency-app';
const String notificationKeyAgencyJoinRequestApp = 'agency-join-request';
const String notificationKeyAgencyAddAdminApp = 'agency-add-admin';
const String notificationKeyAgencyRemoveAdminApp = 'agency-remove-admin';
const String notificationKeyChargeActionNotification =
    'charge-action-notifaction';
