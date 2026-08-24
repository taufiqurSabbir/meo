import 'dart:developer';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/data/model/pusher_credential_model.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/presentation/super_bomb/view/widgets/winner_dialog.dart';
import 'package:pusher_client_socket/pusher_client_socket.dart';

import '../../../room/presentation/super_bomb/view/super_boom_controller.dart';

class PusherService {
  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal();

  late PusherClient pusher;
  late Channel channel;

  void initPusher(PusherCredentialModel pusherData, int roomId) {
    pusher = PusherClient(
      options: PusherOptions(
        cluster: pusherData.appCluster ?? '',
        autoConnect: false,
        host: 'ws.pusherapp.com',
        wsPort: 6001,
        encrypted: true,
        authOptions: PusherAuthOptions(
          '${EndPoints.baseURL}/broadcasting/auth',
          headers: {
            "Authorization": "Bearer ${Methods.getUserToken()}",
          },
        ),
        key: pusherData.appKey ?? '',
      ),
    );

    pusher.connect();

    pusher.onConnectionError((call) {
      log("Connection error: ${call?.message}");
    });

    pusher.onConnectionStateChange((cal) {
      log("Connection state changed from $cal");
    });

    pusher.onConnected(
      (event) {
        connectPusher(roomId);
        log("Pusher connected: $event");
      },
    );
  }

  void disConnect() {
    pusher.disconnect();
  }

  void connectPusher(int roomId) {
    channel =
        pusher.presence(EndPoints.roomChannelName(roomId), subscribe: true);

    channel.bind("room_boom_rewards", (data) {
      log('event received - EventName - $data');
      _tryShowWinnerDialog(data);
    });
  }

  void _tryShowWinnerDialog(dynamic data, {int retryDelayMs = 500}) {
    if (SuperBoomController.superBoomVideo.value == "") {
      // ✅ Condition satisfied → show dialog

      // winners field is a map of IDs
      final winners = data["winners"] as Map<String, dynamic>?;

      if (winners != null) {
        if (winners.containsKey(MyDataModel.getInstance().id.toString())) {
          // ✅ Access the data for this ID
          final winnerData = winners[MyDataModel.getInstance().id.toString()];

          showDialog(
            barrierDismissible: true,
            context: navKey.currentContext!,
            builder: (BuildContext context) {
              return AlertDialog(
                backgroundColor: ColorManager.transparent,
                contentPadding: EdgeInsets.zero,
                content: WinnerDialog(
                  gift: winnerData["image"] ?? "",
                  giftType: winnerData["image_type"] ?? "",
                ),
              );
            },
          );
          Methods.printLog("Fetch Bag Gift After Send Gift");
          di<FetchGiftBloc>().add(const FetchBagGiftEvent());
        }
      }
    } else {
      // ⏳ Retry until condition is satisfied
      Future.delayed(Duration(milliseconds: retryDelayMs), () {
        _tryShowWinnerDialog(data, retryDelayMs: retryDelayMs);
      });
    }
  }

  void disconnectPusher(int roomId) {
    pusher.unsubscribe(EndPoints.roomChannelName(roomId));
    pusher.disconnect();
  }
}
