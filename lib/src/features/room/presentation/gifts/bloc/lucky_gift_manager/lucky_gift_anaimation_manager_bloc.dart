import 'dart:convert';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/view/component/lucky_gift/lucky_gift_animation.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';

class LuckyGiftAnaimationManagerBloc extends Bloc<
    BaseLuckyGiftAnaimationManagerEvent, LuckyGiftAnaimationManagerState> {
  List<int> tempIndex = [];

  List<SeatPosition> tempSeatPosition = [];

  LuckyGiftAnaimationManagerBloc() : super(LuckyGiftAnimationInitial(null)) {
    on<LuckyGiftAnaimationManagerEvent>((event, emit) {
      if (!listEquals(tempIndex, event.index)) {
        List<SeatPosition> seatPosition = [];
        for (var item in event.index) {
          if (item != -1) {
            int idIndex = event.index.indexWhere((element) => element == item);
            if (LuckyGiftController.instance
                    .getSeatPosition(event.ids[idIndex]) !=
                null) {
              seatPosition.add(
                LuckyGiftController.instance.getSeatPosition(
                  event.ids[idIndex],
                )!,
              );
            }
          }
        }
        tempIndex = event.index;
        tempSeatPosition = seatPosition;

        if (state.data != null) {
          emit(LuckyGiftAnimationSucssesState(
              data: state.data! +
                  [
                    LuckyGiftSeatAnimation(
                        img: event.image,
                        numberOfCircles: seatPosition.length,
                        seatPosition: seatPosition)
                  ]));
        } else {
          emit(LuckyGiftAnimationSucssesState(data: [
            LuckyGiftSeatAnimation(
                img: event.image,
                numberOfCircles: seatPosition.length,
                seatPosition: seatPosition)
          ]));
        }
      } else {
        if (state.data != null) {
          emit(LuckyGiftAnimationSucssesState(
              data: state.data! +
                  [
                    LuckyGiftSeatAnimation(
                        img: event.image,
                        numberOfCircles: tempSeatPosition.length,
                        seatPosition: tempSeatPosition)
                  ]));
        } else {
          emit(LuckyGiftAnimationSucssesState(data: [
            LuckyGiftSeatAnimation(
                img: event.image,
                numberOfCircles: tempSeatPosition.length,
                seatPosition: tempSeatPosition)
          ]));
        }
      }
      if (event.fromRtm != true) {
        Map<String, dynamic> mapZego = {
          "action": LuckyGiftController.showLuckyGiftAnimation,
          "messageContent": {
            "message": LuckyGiftController.showLuckyGiftAnimation,
            "seatIndex": event.index,
            "receiversId": event.ids,
            "giftImage": event.image,
            "reciver": event.reciverName,
            "senderName": event.senderName,
            "senderImage": event.senderImage,
            "giftPrice": event.giftPrice,
            "giftNum": event.giftNum,
            "giftPriceT": event.giftPriceT,
            "totalWin": event.totalWin,
          }
        };
        if (MainController.streamType.value == "audio") {
          String map = jsonEncode(mapZego);
          ZegoUIKit.instance.sendInRoomCommand(map, []);
        } else {
          MainController().sendRTM(map: mapZego);
          for (final i in event.ids) {
            MainController.invitedUsersGiftPrices.value[int.parse(i)] =
                (MainController.invitedUsersGiftPrices.value[int.parse(i)] ??
                        0) +
                    int.parse(event.giftPriceT.toString());
          }
          MainController.invitedUsersGiftPrices.notifyListeners();
        }
      }
      if (event.fromRtm == true) {
        di<LuckyGiftBannerForReciverBloc>().add(LuckyGiftBannerForReciverEvent(
            giftImage: event.image,
            receiverName: event.reciverName,
            senderName: event.senderName,
            giftNum: event.giftNum ?? 1,
            totalWin: event.totalWin,
            senderImg: event.senderImage));
      }
    });

    on<InitLuckyGiftAnaimationManagerEvent>((event, emit) {
      tempIndex = [];
      tempSeatPosition = [];
      if (state.data != null) {
        state.data = [];
      }
      emit(LuckyGiftAnimationInitial(null));
    });
  }
}
