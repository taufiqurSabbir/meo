import 'dart:convert';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/gifts/gift.dart';
import 'package:general/src/features/room/presentation/youtube/youtube_controller.dart';
import 'package:general/src/features/room/room.dart';

class BackgroundWidget extends StatelessWidget {
  const BackgroundWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SendGiftBloc, SendGiftStates>(
      bloc: di<SendGiftBloc>(),
      listener: (context, state) {
        if (state is ErrorSendGiftStates) {
          Methods.showToast(
            context,
            isError: true,
            message: state.error,
          );
        } else if (state is SuccessSendGiftStates) {
          ZegoUIKit.instance.sendInRoomMessage(
            ZegoInRoomMessage.jsonBody(
              message: state.message,
              attributes: {
                "img": MyDataModel.getInstance().profile?.image ?? "",
                "bu": MyDataModel.getInstance().bubble ?? "",
                "buId": MyDataModel.getInstance().bubbleId.toString(),
                "sL": MyDataModel.getInstance().level?.senderImage ?? "",
                "rL": MyDataModel.getInstance().level?.receiverImage ?? "",
                "v": MyDataModel.getInstance().vip1?.img1 ?? "",
                "c": MyDataModel.getInstance().vip1?.colorName ?? "",
                'type':'gift'
              },
            ),
          );
          if (GiftBottomBar.giftType == TypeGift.bag) {
            Methods.printLog("Fetch Bag Gift After Send Gift");
            di<FetchGiftBloc>().add(const FetchBagGiftEvent());
          }
        }
      },
      builder: (context, state) {
        return BlocConsumer<OnRoomBloc, OnRoomStates>(
          bloc: di<OnRoomBloc>(),
          listener: (context, state) {
            if (state is RemovePassRoomSucssesState) {
              Methods.showToast(context, message: state.message);
            }
            if (state is ChangeModeRoomSuccessState) {
              Methods.showToast(
                context,
                message: state.message,
              );
            } else if (state is ChangeModeRoomErrorState) {
              Methods.showToast(
                context,
                message: state.message,
              );
            }

            if (state is LockCommentsSuccessState) {
              Map<String, dynamic> mapZego = {
                "messageContent": {
                  "message": "isCommentsClosed",
                  "value": true,
                }
              };
              String map = jsonEncode(mapZego);
              ZegoUIKit.instance.sendInRoomCommand(map, []);
            }

            if (state is UnLockCommentsSuccessState) {
              Map<String, dynamic> mapZego = {
                "messageContent": {
                  "message": "isCommentsClosed",
                  "value": false,
                }
              };
              String map = jsonEncode(mapZego);
              ZegoUIKit.instance.sendInRoomCommand(map, []);
            }
          },
          builder: (context, state) {
            return BlocConsumer<UpdateRoomBloc, UpdateRoomStates>(
              bloc: di<UpdateRoomBloc>(),
              listener: (context, state) {
                if (state.requestState == RequestState.loaded) {
                  Methods.showToast(
                    context,
                    message: StringManager.done.tr(),
                  );
                } else if (state.requestState == RequestState.error) {
                  Methods.showToast(
                    context,
                    message: state.error,
                    isError: true,
                  );
                }
              },
              builder: (context, state) {
                return Stack(
                  children: [
                    ValueListenableBuilder<bool>(
                      valueListenable: YouTubeController.isCinemaMode,
                      builder: (context, value, child) {
                        if (value) {
                          return Container(
                            width: MediaQuery.sizeOf(context).width,
                            height: MediaQuery.sizeOf(context).height,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image:
                                    AssetImage(AssetsManager.cinemaBackground),
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        } else {
                          return const RoomBackground();
                        }
                      },
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}
