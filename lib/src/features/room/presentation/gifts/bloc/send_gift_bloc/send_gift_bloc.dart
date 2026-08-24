import 'dart:async';
import 'dart:convert';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/gift_bloc/gift_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/view/component/normal_gift/gift_bottom_bar.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
part 'send_gift_events.dart';
part 'send_gift_states.dart';

class SendGiftBloc extends Bloc<SendGiftEvents, SendGiftStates> {
  final SendGiftUC _sendGiftUC;

  SendGiftBloc(this._sendGiftUC) : super(const IntialSendGiftStates()) {
    on<SendGiftesEvent>(_sendGiftEvent);
  }

  Future<void> _sendGiftEvent(
    SendGiftesEvent event,
    Emitter<SendGiftStates> emit,
  ) async {
    emit(const LoadingSendGiftStates());
    final result = await _sendGiftUC(
      GiftParameter(
          roomId: event.roomId,
          id: event.id,
          toUid: event.toUid,
          num: event.num,
          toZego: event.toZego,
          giftType: GiftBottomBar.giftType == TypeGift.bag
              ? TypeGift.bag.name
              : null),
    );

    result.fold(
      (failure) => emit(
        ErrorSendGiftStates(
          error: NetworkExceptions.getErrorMessage(failure),
        ),
      ),
      (success) {
        emit(SuccessSendGiftStates(message: success));

        MainController().sendMessage(success, 'gift');

        if ((event.selectedGiftPrice *
                event.numberOfGifts *
                event.userSelected.length) <=
            event.myCoins) {
          var mapInformation = {
            "action": "showGifts",
            "messageContent": {
              "message": "showGifts",
              "showGift": event.giftData?.showImg,
              "giftImg": event.giftData?.img,
              "gift_id": event.giftData?.id,
              "send_id": MyDataModel.getInstance().id,
              "send_name": MyDataModel.getInstance().name ?? "",
              "send_image": MyDataModel.getInstance().profile?.image ?? "",
              "receiver_id": event.userSelected,
              "receiver_name": event.userSelectedName[0],
              "isExpensive": (event.selectedGiftPrice *
                      event.numberOfGifts *
                      event.userSelected.length) >
                  2000,
              "num_gift":
                  (event.numberOfGifts * event.userSelected.length).toString(),
              "plural": false,
              "gift_price": Methods().convertToAbbreviatedString(
                  (event.selectedGiftPrice * int.parse(event.num)) +
                      Methods().convertFromAbbreviatedString(
                          di<GiftBloc>().state.price)),
              "giftTP": event.selectedGiftPrice *
                  event.numberOfGifts *
                  event.userSelected.length,
              "coins": RoomData.instance.myCoins.value,
              "type": event.giftData?.giftType,
              "giftType": event.typeGift,
              "userGiftTP": event.selectedGiftPrice * int.parse(event.num),
            }
          };

          di<GiftBloc>().add(
            UpdateRoomGiftsPriceEvent(
              price: Methods().convertToAbbreviatedString(
                (event.selectedGiftPrice * int.parse(event.num)) +
                    Methods().convertFromAbbreviatedString(
                        di<GiftBloc>().state.price),
              ),
            ),
          );

          for (final i in event.userSelected) {
            MainController.invitedUsersGiftPrices.value[int.parse(i)] =
                (MainController.invitedUsersGiftPrices.value[int.parse(i)] ??
                        0) +
                    (event.selectedGiftPrice * int.parse(event.num));
          }
          MainController.invitedUsersGiftPrices.notifyListeners();

          GiftController().showGifts(
            mapInformation,
            MyDataModel.getInstance().id.toString(),
            GiftController().loadMp4Gift,
            GiftController().loadAnimationGift,
            GiftController().loadAlphaMp4,
            RoomData.instance.room.ownerId.toString(),
          );

          if (MainController.streamType.value == "single_live") {
            MainController().sendRTM(map: mapInformation);
          } else {
            String map = jsonEncode(mapInformation);

            ZegoUIKit.instance.sendInRoomCommand(map, []);
          }
        }
      },
    );
  }
}
