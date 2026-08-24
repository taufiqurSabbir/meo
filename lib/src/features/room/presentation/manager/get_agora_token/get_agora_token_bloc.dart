import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room/domain/entities/agora_tokens_entity.dart';
import 'package:general/src/features/room/domain/use_case/get_agora_token.dart';

part 'get_agora_token_event.dart';
part 'get_agora_token_state.dart';

class GetAgoraTokenBloc extends Bloc<GetAgoraTokenEvent, GetAgoraTokenState> {
  final GetAgoraTokenUC useCase;

  GetAgoraTokenBloc(this.useCase) : super(const GetAgoraTokenState()) {
    on<GetAgoraTokenEvent>((event, emit) async {
      final Map<dynamic, dynamic>? roomMap =
          HiveManager().getData(KeysManager.roomTokensBox, event.roomId);

      final Map<dynamic, dynamic>? rtrmMap =
          HiveManager().getData(KeysManager.rtmTokensBox, event.roomId);

      if (roomMap != null && rtrmMap != null) {
        DateTime currentTime = DateTime.now();
        DateTime expirationTime = roomMap['time_expiration'];
        DateTime rtrmExpirationTime = rtrmMap['time_expiration'];

        DateTime twoHoursBeforeRtrmExpiration =
            rtrmExpirationTime.subtract(const Duration(hours: 2));

        DateTime twoHoursBeforeExpiration =
            expirationTime.subtract(const Duration(hours: 2));

        if (currentTime.isAfter(twoHoursBeforeExpiration) ||
            currentTime.isAfter(twoHoursBeforeRtrmExpiration)) {
          await _fetchAndSaveNewToken(event, emit);
        } else {
        //  AgoraVideoController.userToken = roomMap['token'];
        //  AgoraVideoController.rtmToken = rtrmMap['token'];
          event.onTap.call();
        }
      } else {
        await _fetchAndSaveNewToken(event, emit);
      }
    });
  }

  Future<void> _fetchAndSaveNewToken(GetAgoraTokenEvent event, emit) async {
    final result = await useCase(event.roomId);

    result.fold((l) {
      emit(state.copyWith(
          requestState: RequestState.error,
          message: NetworkExceptions.getErrorMessage(l)));
    }, (r) {
   //   AgoraVideoController.userToken = r.data!.rtcToken;
    //  AgoraVideoController.rtmToken = r.data!.rtmToken;
      event.onTap.call();

      HiveManager().saveData<Map<dynamic, dynamic>>(
          KeysManager.roomTokensBox, event.roomId, {
        'token': r.data!.rtcToken,
        'time_expiration': DateTime.now().add(const Duration(days: 1)),
      });
      HiveManager().saveData<Map<dynamic, dynamic>>(
          KeysManager.rtmTokensBox, event.roomId, {
        'token': r.data!.rtmToken,
        'time_expiration': DateTime.now().add(const Duration(days: 1)),
      });

      emit(state.copyWith(requestState: RequestState.loaded, token: r.data));
    });
  }
}
