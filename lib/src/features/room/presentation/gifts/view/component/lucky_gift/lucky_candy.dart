import 'dart:async';
import 'dart:convert';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/gift_bloc/gift_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/view/component/normal_gift/gift_bottom_bar.dart';
import 'package:general/src/features/room/presentation/gifts/view/component/normal_gift/gift_user_only.dart';
import 'package:general/src/features/room/presentation/gifts/view/gift_room_page.dart';
import 'package:general/src/features/room/presentation/manager/manger_lucky_gift_banner/lucky_gift_banner_event.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class LuckyGiftTimerController {
  LuckyGiftTimerController._();
  static final LuckyGiftTimerController instance = LuckyGiftTimerController._();

  final ValueNotifier<double> percentNotifier = ValueNotifier<double>(0.0);
  Timer? timer;
  bool isRunning = false;

  void start() {
    if (isRunning) return;
    isRunning = true;
    timer = Timer.periodic(const Duration(milliseconds: 1), (t) {
      if (percentNotifier.value >= 1.0) {
        stop();
        percentNotifier.value = 1.0;
        return;
      }
      percentNotifier.value += 0.00060;
    });
  }

  void stop() {
    timer?.cancel();
    timer = null;
    isRunning = false;
  }

  void reset() {
    percentNotifier.value = 0.0;
  }
}

class LuckyCandy extends StatefulWidget {
  final EnterRoomModel roomData;
  final bool showData;

  const LuckyCandy({
    required this.roomData,
    super.key,
    required this.showData,
  });

  @override
  LuckyCandyState createState() => LuckyCandyState();
}

class LuckyCandyState extends State<LuckyCandy> with TickerProviderStateMixin {
  late Timer requestTimer;
  late Timer animationPositionTimer;
  int x = -1;

  List<String> ids = []; // select gift

  @override
  void initState() {
    LuckyGiftController.instance.tempLuckyGiftData.clear();
    LuckyGiftTimerController.instance.start();

    requestTimer = Timer.periodic(
      const Duration(seconds: 1),
      (t) {
        if (LuckyGiftController.instance.numOfRequest != 0) {
          sendGift(
            roomOwnerId: widget.roomData.ownerId.toString(),
            context: context,
          );
        }
      },
    );

    animationPositionTimer =
        Timer.periodic(const Duration(milliseconds: 120), (t) async {
      if (LuckyGiftController.instance.tempLuckyGiftData.isNotEmpty) {
        if (LuckyGiftController
                .instance.tempLuckyGiftData[0].combo?.isNotEmpty ??
            false) {
          showAnimationPosition(
              data: LuckyGiftController.instance.tempLuckyGiftData[0]);
          LuckyGiftController.instance.tempLuckyGiftData[0].combo?.removeAt(0);
        } else {
          LuckyGiftController.instance.tempLuckyGiftData.removeAt(0);
          x = -1;
        }
      } else {
        if (LuckyGiftTimerController.instance.percentNotifier.value >= 1.0) {
          endAllLuckyGift(context: navKey.currentState!.context);
        }
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    requestTimer.cancel();
    animationPositionTimer.cancel();
    GiftBottomBar.typeCandy.value = TypeCandy.non;
    endAllLuckyGift(context: navKey.currentState!.context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        LuckyGiftController.instance.numOfRequest++;
        LuckyGiftTimerController.instance.reset();
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          ValueListenableBuilder<double>(
            valueListenable: LuckyGiftTimerController.instance.percentNotifier,
            builder: (context, percent, child) {
              if (percent >= 1.0) {
                return const SizedBox.shrink();
              }
              return ClipRRect(
                borderRadius: 50.radius,
                child: CircularPercentIndicator(
                  radius: 34.0.r,
                  lineWidth: 3,
                  animation: true,
                  curve: Curves.ease,
                  animateFromLastPercent: true,
                  addAutomaticKeepAlive: true,
                  percent: percent < 1 ? percent : 1,
                  backgroundColor: ColorManager.grey3,
                  fillColor: ColorManager.black,
                  progressColor: ColorManager.primary,
                ),
              );
            },
          ),
          Center(
            child: Text(
              StringManager.send.tr(),
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: ColorManager.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> endAllLuckyGift({required BuildContext context}) async {
    GiftScreen.chosenGift = null;
    di<GiftBloc>().add(
      const ChangeGiftDataEvent(numOfGift: -1, giftId: -1, giftPrice: -1),
    );

    LuckyGiftTimerController.instance.stop();
    LuckyGiftTimerController.instance.reset();
    LuckyGiftController.instance.dispose();

    //xx await Future.delayed(const Duration(milliseconds: 500));

    // await LuckGiftBannerWidget.controllerBanner.reverse();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // LuckGiftBannerWidget.controllerBanner.dispose();
      di<LuckyGiftBannerBloc>().add(EndBannerEvent());
      di<LuckyGiftAnaimationManagerBloc>()
          .add(const InitLuckyGiftAnaimationManagerEvent());
      GiftBottomBar.typeCandy.value = TypeCandy.non;

      final mapZego = {
        "action": LuckyGiftController.endLuckyGiftforReciver,
        "messageContent": {
          "message": LuckyGiftController.endLuckyGiftforReciver
        }
      };

      if (MainController.streamType.value == "audio") {
        await ZegoUIKit.instance.sendInRoomCommand(jsonEncode(mapZego), []);
      } else {
        MainController().sendRTM(map: mapZego);
      }
    });
  }

  void sendGift({
    required String roomOwnerId,
    required BuildContext context,
  }) {
    final giftId = di<GiftBloc>().state.giftId;
    if (giftId.toString().isEmpty) return;
    if (LuckyGiftController.instance.numOfRequest <= 0) return;

    List<String> userSelected = [];
    GiftUser.userSelected.value.forEach((key, value) {
      userSelected.add(value.userId);
    });

    String toUid = "";
    for (int i = 0; i < userSelected.length; i++) {
      toUid += '${userSelected[i]},';
    }

    final receiver = (userSelected.isEmpty && GiftUserOnly.userSelected == "")
        ? ""
        : (GiftUserOnly.userSelected == ""
            ? toUid.substring(0, toUid.length - 1)
            : GiftUserOnly.userSelected);

    di<LuckyGiftBannerBloc>().add(
      SendLuckyGiftEvent(
        roomId: RoomData.instance.room.id.toString(),
        id: giftId.toString(),
        toUid: receiver,
        num: GiftBottomBar.numberOfGift.value.toString(),
        count: LuckyGiftController.instance.numOfRequest.toString(),
      ),
    );

    LuckyGiftController.instance.numOfRequest = 0;
    ids = List.from(userSelected);
  }

  void showAnimationPosition({required LuckyGiftModel data}) async {
    List<int> indexes = data.position ?? [-1];
    List<String> receiversId = data.receiversId ?? [];
    List<String> ids = [];
    List<int> selectedIndexes = [];

    int giftNumber = 0;
    int totalWin = 0;

    if (x == -1) {
      giftNumber = data.giftNum ?? 0;
      totalWin = data.totalWin ?? 0;
      x = 0;
    }

    if (MainController.streamType.value == "audio") {
      for (final i in indexes) {
        if (RoomScreenState.seatAvatarIds.containsKey(i)) {
          ids.add(RoomScreenState.seatAvatarIds[i] ?? '');
          selectedIndexes.add(i);
        }
      }
    } else {
      for (final i in receiversId) {
        if (RoomScreenState.seatAvatarIds.containsValue(i)) {
          ids.add(i);
          selectedIndexes.add(int.parse(i));
        }
      }
    }

    di<LuckyGiftAnaimationManagerBloc>().add(
      LuckyGiftAnaimationManagerEvent(
        giftPrice: data.giftPrice,
        index: selectedIndexes,
        ids: ids,
        image: data.giftImage ?? "",
        totalWin: totalWin,
        reciverName: data.receiverName ?? "",
        senderName: data.senderName ?? "",
        giftNum: giftNumber,
        senderImage: data.senderImg ?? "",
        giftPriceT: data.giftPriceT ?? 0,
      ),
    );
  }
}
