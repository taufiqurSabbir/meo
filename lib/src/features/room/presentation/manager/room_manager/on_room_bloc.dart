import 'dart:convert';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/domain/use_case/lock_comments_uc.dart';
import 'package:general/src/features/room/domain/use_case/send_yallow_banner_uc.dart';
import 'package:general/src/features/room/room.dart';

class OnRoomBloc extends Bloc<OnRoomEvents, OnRoomStates> {
  final ExitRoomUC exitRoomUC;
  final BackGroundUC backGroundUseCase;
  final RemovePassRoomUC removePassRoomUC;
  final UpMicUC upMicUseCase;
  final LeaveMicUC leaveMicUC;
  final MuteMicUC muteMicUC;
  final UnMuteMicUC unMuteMicUC;
  final LockMicUC lockMicUC;
  final UnLockMicUC unLockMicUC;
  final ChangeRoomModeUC changeRoomModeUC;
  final SendYallowBannerUC sendYallowBannerUC;
  final UnLockCommentsUC unLockCommentsUC;
  final LockCommentsUC lockCommentsUC;

  static OnRoomBloc get(context) => BlocProvider.of(context);

  OnRoomBloc(
      {required this.exitRoomUC,
      required this.upMicUseCase,
      required this.backGroundUseCase,
      required this.changeRoomModeUC,
      required this.removePassRoomUC,
      required this.leaveMicUC,
      required this.muteMicUC,
      required this.lockMicUC,
      required this.unLockMicUC,
      required this.sendYallowBannerUC,
      required this.unMuteMicUC,
      required this.lockCommentsUC,
      required this.unLockCommentsUC})
      : super(const OnRoomInitialState()) {
    on<InitRoomEvent>((event, emit) async {
      emit(const OnRoomInitialState());
    });

    on<ExitRoomEvent>((event, emit) async {
      final result = await exitRoomUC.call(event.roomId);

      result.fold(
        (left) => emit(ExitRoomErrorMessageState(
            errorMessage: NetworkExceptions.getErrorMessage(left))),
        (right) {
          emit(
            const ExitRoomSuccesMessageState(succesMessage: "You leave room"),
          );
        },
      );
    });

    on<RemovePassRoomEvent>((event, emit) async {
      final result = await removePassRoomUC.call(event.roomId);

      result.fold(
        (left) => emit(RemovePassRoomErrorState(
            message: NetworkExceptions.getErrorMessage(left))),
        (right) => emit(RemovePassRoomSucssesState(
            message: StringManager.youRemoveYourPassword.tr())),
      );
    });

    on<GetBackGroundEvent>(((event, emit) async {
      emit(GetBackGroundloadingState());
      final result = await backGroundUseCase.call();

      result.fold((left) {
        emit(GetBackGroundErrorState(
            message: NetworkExceptions.getErrorMessage(left)));
      }, (right) {
        emit(GetBackGroundSucsseState(data: right));
      });
    }));

    on<UpMicEvent>(((event, emit) async {
      emit(UpMicLoadingState());
      final result = await upMicUseCase.call(UpMicrophoneParameter(
          roomId: event.roomId,
          userId: event.userId,
          position: event.position,
          isSwitch: event.isSwitch));

      result.fold(
        (left) => emit(
            UpMicErrorState(message: NetworkExceptions.getErrorMessage(left))),
        (right) {
          if (ZegoUIKitPrebuiltLiveAudioRoomController().pip.private.isInPIP) {
            ZegoUIKitPrebuiltLiveAudioRoomController()
                .seat
                .audience
                .take(int.parse(event.position));
          }
          emit(
            UpMicSucssesState(
              index: event.position,
              isForce: event.isForce ?? false,
              isUpdateOwner: event.isUpdateOwner ?? false,
              isDeleteAfterOwnerLeft: event.isDeleteAfterOwnerLeft ?? false,
            ),
          );
        },
      );
    }));

    on<LeaveMicEvent>(((event, emit) async {
      emit(LeaveMicLoadingState());
      final result = await leaveMicUC.call(
          UpMicrophoneParameter(roomId: event.roomId, userId: event.userId));

      result.fold(
        (left) => emit(LeaveMicErrorState(
            message: NetworkExceptions.getErrorMessage(left))),
        (right) => emit(LeaveMicSucssesState(message: right)),
      );
    }));

    on<MuteMicEvent>(((event, emit) async {
      emit(MuteMicLoadingState());
      final result = await muteMicUC.call(UpMicrophoneParameter(
          roomId: event.roomId, position: event.position));
      result.fold(
        (left) => emit(MuteMicErrorState(
            message: NetworkExceptions.getErrorMessage(left))),
        (right) => emit(MuteMicSucssesState(message: right)),
      );
    }));

    on<UnMuteMicEvent>(((event, emit) async {
      emit(UnMuteMicLoadingState());
      final result = await unMuteMicUC.call(UpMicrophoneParameter(
          roomId: event.roomId, position: event.position));

      result.fold(
        (left) {
          emit(UnMuteMicErrorState(
              message: NetworkExceptions.getErrorMessage(left)));
        },
        (right) => emit(UnMuteMicSucssesState(message: right)),
      );
    }));
    on<LockMicEvent>(
      (event, emit) async {
        emit(LockMicLoadingState());

        final result = await lockMicUC.call(
          UpMicrophoneParameter(
            roomId: event.roomId,
            position: event.position,
          ),
        );

        result.fold(
          (left) {
            final errorMessage = NetworkExceptions.getErrorMessage(left);
            Methods.showToast(event.context,
                message: NetworkExceptions.getErrorMessage(left),
                isError: true);

            emit(LockMicErrorState(message: errorMessage));
          },
          (right) {
            final currentMap =
                Set<int>.from(RoomData.instance.unavailableSeats.value);
            currentMap.add(int.parse(event.position));
            RoomData.instance.unavailableSeats.value = currentMap;
            RoomData.instance.unavailableSeats.notifyListeners();

            final map = jsonEncode({
              "messageContent": {
                "message": "lock_seat",
                'index': int.parse(event.position)
              }
            });

            ZegoUIKit.instance.sendInRoomCommand(map, []);
            emit(LockMicSuccessState(
                message: right, seatIndex: int.parse(event.position)));
          },
        );
      },
    );

    on<UnLockMicEvent>((event, emit) async {
      emit(UnLockMicLoadingState());

      final result = await unLockMicUC.call(
        UpMicrophoneParameter(
          roomId: event.roomId,
          position: event.position,
        ),
      );

      result.fold(
        (left) {
          final errorMessage = NetworkExceptions.getErrorMessage(left);
          Methods.showToast(event.context,
              message: NetworkExceptions.getErrorMessage(left), isError: true);

          emit(UnLockMicErrorState(message: errorMessage));
        },
        (right) {
          final currentMap =
              Set<int>.from(RoomData.instance.unavailableSeats.value);
          currentMap.remove(int.parse(event.position));
          RoomData.instance.unavailableSeats.value = currentMap;
          RoomData.instance.unavailableSeats.notifyListeners();

          final map = jsonEncode({
            "messageContent": {
              "message": "lock_seat",
              'index': int.parse(event.position)
            }
          });

          ZegoUIKit.instance.sendInRoomCommand(map, []);
          emit(UnLockMicSuccessState(
              message: right, seatIndex: int.parse(event.position)));
        },
      );
    });

    on<ChangeModeRoomEvent>(((event, emit) async {
      emit(ChangeModeRoomLoadingState());
      final result = await changeRoomModeUC.call(ChangeRoomModeParameter(
        roomId: event.roomId,
        gameId: event.gameId,
        mode: event.roomMode,
      ));

      result.fold(
        (left) => emit(ChangeModeRoomErrorState(
            message: NetworkExceptions.getErrorMessage(left))),
        (right) => emit(ChangeModeRoomSuccessState(message: right)),
      );
    }));

    on<SendYallowBannerEvent>(((event, emit) async {
      emit(SendYallowBannerLoadingState());
      final result = await sendYallowBannerUC.call(
        SendPobUpPram(
          roomId: event.roomId,
          message: event.message,
        ),
      );
      result.fold(
        (left) => emit(SendYallowBannerErrorState(
            message: NetworkExceptions.getErrorMessage(left))),
        (right) => emit(SendYallowBannerSuccessState(message: right.message)),
      );
    }));

    on<LockCommentsEvent>(((event, emit) async {
      emit(LockCommentsLoadingState());
      final result = await lockCommentsUC
          .call(LockCommentsParameter(roomId: event.roomId, status: 1));

      result.fold(
        (left) => emit(LockCommentsErrorState(
            message: NetworkExceptions.getErrorMessage(left))),
        (right) => emit(LockCommentsSuccessState(message: right)),
      );
    }));

    on<UnLockCommentsEvent>(((event, emit) async {
      emit(UnLockCommentsLoadingState());
      final result = await unLockCommentsUC.call(
        LockCommentsParameter(
          roomId: event.roomId,
          status: 0,
        ),
      );

      result.fold(
        (left) => emit(UnLockCommentsErrorState(
            message: NetworkExceptions.getErrorMessage(left))),
        (right) => emit(UnLockCommentsSuccessState(message: right)),
      );
    }));
  }
}
