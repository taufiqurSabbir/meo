import 'package:audioplayers/audioplayers.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_event.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/room.dart';
import 'package:general/src/features/room_live/compnents/messages/bloc/messages_bloc.dart';
import 'package:general/src/features/room_live/compnents/messages/bloc/messages_event.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_bloc.dart';
import 'package:general/src/features/room_live/compnents/music/bloc/music_bloc/music_event.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/src/features/room_live/controllers/zego_video_controller.dart';

void rtmVideoHandler(
    {required Map<String, dynamic> result,
    required int userID,
    required BuildContext context}) async {
  if (result['action'] == 'music') {
    String action = result['sub_action'];

    if (action == MusicAction.play.toString()) {
      await di<MusicSingleLiveBloc>()
          .state
          .audioPlayer
          .play(UrlSource(EndPoints.getImage(result['song_name'])));
      await di<MusicSingleLiveBloc>()
          .state
          .audioPlayer
          .seek(Methods().stringToDuration(result['position']));
      di<MusicSingleLiveBloc>().add(const SetPlayMusicForReceiverEvent(true));
    } else if (action == MusicAction.pause.toString()) {
      await di<MusicSingleLiveBloc>().state.audioPlayer.pause();
      di<MusicSingleLiveBloc>().add(const SetPlayMusicForReceiverEvent(false));
    } else if (action == MusicAction.kill.toString()) {
      await di<MusicSingleLiveBloc>().state.audioPlayer.pause();
      di<MusicSingleLiveBloc>().add(const SetPlayMusicForReceiverEvent(false));
    } else if (action == MusicAction.resume.toString()) {
      await di<MusicSingleLiveBloc>().state.audioPlayer.resume();
      di<MusicSingleLiveBloc>().add(const SetPlayMusicForReceiverEvent(true));
      di<MusicSingleLiveBloc>().add(const SetPlayMusicForReceiverEvent(true));
    } else if (action == MusicAction.volume.toString()) {
      final double v = result['volume'];
      await di<MusicSingleLiveBloc>().state.audioPlayer.setVolume(v / 100);
    } else if (action == MusicAction.seekTo.toString()) {
      await di<MusicSingleLiveBloc>()
          .state
          .audioPlayer
          .seek(Methods().stringToDuration(result['position']));
    } else if (action == MusicAction.playerExit.toString()) {
      di<MusicSingleLiveBloc>().state.audioPlayer.pause();
      di<MusicSingleLiveBloc>().add(const SetPlayMusicForReceiverEvent(false));
    }
  } else if (result['action'] == showGifts) {
    di<GiftBloc>().add(
      UpdateRoomGiftsPriceEvent(
        price: result[messageContent][roomGiftsPriceKey] ?? "",
      ),
    );
    for (final i in result[messageContent]['receiver_id']) {
      MainController.invitedUsersGiftPrices.value[int.parse(i)] =
          (MainController.invitedUsersGiftPrices.value[int.parse(i)] ?? 0) +
              int.parse(result[messageContent]["userGiftTP"].toString());
    }
    MainController.invitedUsersGiftPrices.notifyListeners();
    if (MyDataModel.getInstance().roomEffects!.showGift!) {
      GiftController().showGifts(
        result,
        userID.toString(),
        GiftController().loadMp4Gift,
        GiftController().loadAnimationGift,
        GiftController().loadAlphaMp4,
        RoomData.instance.room.ownerId.toString(),
      );
    }
  } else if (result['action'] == 'message') {
    di<MessagesBloc>().add(AddMessage(
        text: result['message'],
        data: result['data'] ?? {},
        senderName: result['senderName'],
        senderImage: result['senderImage'],
        senderId: result['senderId'],
        type: result['messageType']));
  } else if (result['action'] == LuckyGiftController.endLuckyGiftforReciver) {
    di<LuckyGiftBannerForReciverBloc>()
        .add(const EndLuckyGiftBannerForReciverEvent());
  } else if (result['action'] == LuckyGiftController.showLuckyGiftAnimation) {
    di<GiftBloc>().add(
        UpdateRoomGiftsPriceEvent(price: result[messageContent]["giftPrice"]));
    final receiversId = result[messageContent]["receiversId"].cast<String>();
    final ids = <String>[];
    final selectedIndexes = <int>[];
    for (final i in receiversId) {
      MainController.invitedUsersGiftPrices.value[int.parse(i)] =
          (MainController.invitedUsersGiftPrices.value[int.parse(i)] ?? 0) +
              int.parse(result[messageContent]["giftPriceT"].toString());

      if (RoomScreenState.seatAvatarIds.containsValue(i)) {
        ids.add(i);
        selectedIndexes.add(int.parse(i));
      }
    }
    MainController.invitedUsersGiftPrices.notifyListeners();

    di<LuckyGiftAnaimationManagerBloc>().add(
      LuckyGiftAnaimationManagerEvent(
        index: selectedIndexes,
        ids: ids,
        image: result[messageContent]["giftImage"],
        reciverName: result[messageContent]["reciver"],
        senderName: result[messageContent]["senderName"],
        senderImage: result[messageContent]["senderImage"],
        giftNum: result[messageContent]["giftNum"],
        giftPriceT: result[messageContent]["giftPriceT"],
        totalWin: result[messageContent]["totalWin"],
        fromRtm: true,
      ),
    );
  } else if (result['action'] == userEntro) {
    if (MyDataModel.getInstance().roomEffects?.showEntring ?? true) {
      GiftController().userEntro(result, GiftController().userIntroData);
    }
  } else if (result["action"] == "kickout") {
    MainController().kicKoutMember(
      result,
    );
  } else if (result['action'] == "remove_chat") {
    di<MessagesBloc>().add(ClearMessages());
  } else if (result['action'] == "invite") {
    if (result["userId"] == MyDataModel.getInstance().id) {
      showDialog(
        context: navKey.currentState!.context,
        barrierDismissible: false,
        builder: (context) => AnimatedDialog(
          onTap: () async {
            MainController().goLive(
              result["userId"],
              result['userName'] ?? "",
            );
            Navigator.pop(context);
          },
          onTapCancel: () async {
            Navigator.pop(context);
          },
          title: StringManager.invitToLive.tr(),
          description: StringManager.liveHostInvite.tr(),
        ),
      );
    }
  } else if (result['action'] == "accept invitation") {
    if (!MainController.invitedUsers.value.contains(result["userId"])) {
      MainController.invitedUsers.value.add(result["userId"]);
      MainController.invitedUsers.notifyListeners();
      ZegoUIKitUser zegoUIKitUser = ZegoUIKitUser(
        id: result["userId"].toString(),
        name: result['userName'].toString(),
      );
      RoomScreenState.seatAvatarKeys
          .putIfAbsent(result["userId"].toString(), () => GlobalKey());
      RoomScreenState.seatAvatarIds[GiftUser.userOnMicsForGifts.length] =
          result["userId"].toString();

      GiftUser.userOnMicsForGifts
          .putIfAbsent(result["userId"], () => zegoUIKitUser);

      MainController.invitedUsersGiftPrices.value[result["userId"]] =
          result["giftPrice"];
      MainController.invitedUsersGiftPrices.notifyListeners();
    }
    ZegoController().setVideoConfig();
  } else if (result['action'] == "close_invitation") {
    if (result["userId"] == MyDataModel.getInstance().id) {
      MainController.waitingInvitationUsers.value.remove(result["userId"]);
      MainController.waitingInvitationUsers.notifyListeners();
      ZegoController().takeOffSeat(result["userId"]);
    }
    GiftUser.userOnMicsForGifts
        .removeWhere((key, value) => value.id == result["userId"].toString());
    MainController.invitedUsers.value.remove(result["userId"]);
    MainController.invitedUsers.notifyListeners();
    ZegoController().setVideoConfig();
  } else if (result['action'] == "ask_invitation_from_host") {
    if (RoomData.instance.room.ownerId == MyDataModel.getInstance().id) {
      if (!MainController.waitingInvitationUsers.value
          .contains(result['userId'])) {
        MainController.waitingInvitationUsers.value.add(result['userId']);
        MainController.waitingInvitationUsers.notifyListeners();

        Methods.showToast(
          navKey.currentState!.context,
          message: StringManager.newrequest,
        );
      }
    }
  } else if (result['action'] == "host_accept_invitation") {
    if (result["userId"] == MyDataModel.getInstance().id) {
      MainController().goLive(result["userId"], result['userName']);
      MainController.waitingInvitationUsers.value.remove(result["userId"]);
    }
  } else if (result['action'] == "host_reject_invitation") {
    if (result["userId"] == MyDataModel.getInstance().id) {
      MainController.waitingInvitationUsers.value.remove(result["userId"]);
      Methods.showToast(
        navKey.currentState!.context,
        message: StringManager.rejectedrequest.tr(),
        isError: true,
      );
    }
  } else if (result['action'] == 'host_exit') {
    Methods().exitFromRoom(
      RoomData.instance.room.ownerId.toString(),
      RoomData.instance.room.id ?? -1,
      context,
    );
    if (LayoutPage.isKeepInRoom.value) {
      LayoutPage.isKeepInRoom.value = false;
    } else {
      Navigator.pushReplacementNamed(
        context,
        Routes.endedLiveScreen,
        arguments: RoomEntity(
          name: result['room_name'],
          cover: result['room_cover'],
          roomBackground: result['room_cover'],
        ),
      );
    }
  } else if (result["action"] == "update admin") {
    di<MessagesBloc>().add(AddMessage(
        text: result['message'],
        senderName: result['sender_name'],
        senderImage: result['sender_image'],
        senderId: result['senderId'],
        type: result['messageType']));
    if (result["sub_action"] == 'add admin') {
      MainController.adminsId.add(result['admin_id']);
    } else {
      MainController.adminsId.remove(result['admin_id']);
    }
  } else if (result["action"] == "kickout") {
    MainController().kicKoutMember(
      result,
    );
  } else if (result["action"] == "disable_comments") {
    MainController.commentsDisabled.value =
        !MainController.commentsDisabled.value;
  } else if (result['action'] == 'call_state') {
    if (result['state'] == "call_started") {
      MainController.callState.value = true;
      MainController.callState.notifyListeners();
    } else if (result['state'] == "call_ended") {
      MainController.callState.value = false;
      MainController.callState.notifyListeners();
    }
  } else if (result['messageContent']['message'] == "lucky_gift_winner") {
    di<LuckyGiftWinBloc>().add(AddLuckyWinEvent(
      winTimes: result[messageContent]['winTimes'],
      winnerImage: result[messageContent]['winnerImage'],
    ));
  } else if (result['messageContent']['message'] == showLuckyBoxKey) {
    showLuckyBox(result);
  } else if (result['messageContent']['message'] == hideLuckyBoxKey) {
    hideLuckyBox(result);
  } else if (result['messageContent']['message'] == winnerLuckyBoxKey) {
    pickFromLuckyBox(
      result,
      navKey.currentContext!,
    );
  } else if (result['messageContent']['message'] == "banRoom") {
    if (result[messageContent]['roomId'].toString() ==
        RoomData.instance.room.id.toString()) {
      await Methods().exitFromRoom(
        ownerId,
        RoomData.instance.room.id ?? 0,
        navKey.currentContext!,
        callback: () {
          Navigator.popUntil(
            navKey.currentContext!,
            (route) => route.settings.name == Routes.layout,
          );
          showDialog(
            barrierDismissible: true,
            context: navKey.currentContext!,
            builder: (BuildContext context) {
              return AlertDialog(
                backgroundColor: ColorManager.transparent,
                contentPadding: EdgeInsets.zero,
                content: AnimatedOpacity(
                  opacity: 1.0,
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    height: 50.h,
                    width: 200.w,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorManager.redIcons,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        StringManager.liveBanned.tr(),
                        style: const TextStyle(color: ColorManager.white),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    }
  }
}
