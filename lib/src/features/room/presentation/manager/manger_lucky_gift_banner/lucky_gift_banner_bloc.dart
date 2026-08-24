import 'dart:convert';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/data/model/lucky_gift_model.dart';
import 'package:general/src/features/room/domain/use_case/send_lucky_gift_uc.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_bloc.dart';
import 'package:general/src/features/room/presentation/gifts/bloc/lucky_gift_win_bloc/lucky_gift_win_event.dart';
import 'package:general/src/features/room/presentation/manager/manger_lucky_gift_banner/lucky_gift_banner_event.dart';
import 'package:general/src/features/room/presentation/manager/manger_lucky_gift_banner/lucky_gift_banner_state.dart';
import 'package:general/src/features/room_live/controllers/main_controller.dart';
import 'package:general/zego/zego_uikit/src/services/uikit_service.dart';

class LuckyGiftBannerBloc
    extends Bloc<BaseLuckyGiftBannerEvent, LuckyGiftBannerState> {
  final SendLuckyGiftUC sendLuckyGiftUc;
  int giftNum = 1;
  int totalWin = 0;
  int isFrist = 0;

  LuckyGiftBannerPram _data =
      LuckyGiftBannerPram(data: null, giftNum: null, isFirst: null, totalWin: null);
  LuckyGiftBannerBloc({required this.sendLuckyGiftUc})
      : super(LuckyGiftBannerInitial()) {
    on<SendLuckyGiftEvent>(
      (event, emit) async {
        if (_data.data == null) {
          emit(SendLuckyGiftLoadingState());
        } else {
          emit(
            SendLuckyGiftLoadingState(
              giftNum: _data.giftNum,
              data: _data.data,
              totalWin: _data.totalWin,
              isFirst: _data.isFirst,
            ),
          );
        }
        final result = await sendLuckyGiftUc.call(
          GiftParameter(
            id: event.id,
            num: event.num,
            roomId: event.roomId,
            toUid: event.toUid,
            toZego: true,
            count: event.count,
          ),
        );
        result.fold(
          (left) => emit(SendLuckyGiftErrorStateState(
              error: NetworkExceptions.getErrorMessage(left))),
          (right) {
            isFrist++;
            if (_data.data?.giftImage != right.data?.giftImage) {
              giftNum = 0;
              totalWin = 0;
            }

            _data.data = right.data;
            _data.giftNum = giftNum + (right.data?.giftNum ?? 0);
            _data.totalWin = totalWin + (right.data?.totalWin ?? 0);
            _data.isFirst = isFrist;
            giftNum = giftNum + (right.data?.giftNum ?? 0);
            totalWin = totalWin + (right.data?.totalWin ?? 0);
            emit(
              SendLuckyGiftSucssesState(
                data: right.data!,
                giftNum: giftNum,
                isFirst: isFrist,
                totalWin: totalWin,
              ),
            );
            if (right.data!.winTimes != 0 && right.data!.winTimes! < 250) {
              try {
                di<LuckyGiftWinBloc>().add(AddLuckyWinEvent(
                  winTimes: right.data!.winTimes!,
                  winnerImage: MyDataModel.getInstance().profile?.image ?? '',
                ));
                if (right.data!.winTimes == 50 || right.data!.winTimes == 100) {
                  Map<String, dynamic> mapZego = {
                    "action": "lucky_gift_winner",
                    "messageContent": {
                      "message": "lucky_gift_winner",
                      "winTimes": right.data!.winTimes!,
                      "winnerImage":
                          MyDataModel.getInstance().profile?.image ?? '',
                    }
                  };
                  if (MainController.streamType.value == "audio") {
                    String map = jsonEncode(mapZego);
                    ZegoUIKit.instance.sendInRoomCommand(map, []);
                  } else {
                    MainController().sendRTM(map: mapZego);
                  }
                }
              } catch (_) {}
            }
          },
        );
      },
    );

    on<EndBannerEvent>((event, emit) {
      emit(LuckyGiftBannerInitial());
      giftNum = 0;
      totalWin = 0;
      isFrist = 0;
      _data = LuckyGiftBannerPram(
        data: null,
        giftNum: null,
        isFirst: null,
      );
    });
  }
}

class LuckyGiftBannerPram {
  int? giftNum;
  LuckyGiftModel? data;
  int? isFirst;
  int? totalWin;

  LuckyGiftBannerPram({this.isFirst, this.data, this.giftNum, this.totalWin});
}
