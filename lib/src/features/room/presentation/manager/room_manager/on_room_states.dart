import 'package:general/src/features/room/data/model/background_model.dart';
import 'package:equatable/equatable.dart';

abstract class OnRoomStates extends Equatable {
  const OnRoomStates();

  @override
  List<Object?> get props => [];
}

class OnRoomInitialState extends OnRoomStates {
  const OnRoomInitialState();
}

class OnRoomLoadingState extends OnRoomStates {
  const OnRoomLoadingState();
}

class ExitRoomErrorMessageState extends OnRoomStates {
  final String errorMessage;

  const ExitRoomErrorMessageState({required this.errorMessage});
}

class ExitRoomSuccesMessageState extends OnRoomStates {
  final String succesMessage;

  const ExitRoomSuccesMessageState({required this.succesMessage});
}

class GetBackGroundloadingState extends OnRoomStates {}

class GetBackGroundErrorState extends OnRoomStates {
  final String message;
  const GetBackGroundErrorState({required this.message});
}

class GetBackGroundSucsseState extends OnRoomStates {
  final List<BackgroundModel> data;
  const GetBackGroundSucsseState({required this.data});
}

class RemovePassRoomLoadingState extends OnRoomStates {}

class RemovePassRoomErrorState extends OnRoomStates {
  final String message;
  const RemovePassRoomErrorState({required this.message});
}

class RemovePassRoomSucssesState extends OnRoomStates {
  final String message;
  const RemovePassRoomSucssesState({required this.message});
}

class UpMicLoadingState extends OnRoomStates {}

class UpMicErrorState extends OnRoomStates {
  final String message;
  const UpMicErrorState({required this.message});
}

class UpMicSucssesState extends OnRoomStates {
  final String index;
  final bool isForce;
  final bool isUpdateOwner;
  final bool isDeleteAfterOwnerLeft;
  const UpMicSucssesState({
    required this.index,
    required this.isForce,
    required this.isUpdateOwner,
    required this.isDeleteAfterOwnerLeft,
  });
}

class LeaveMicLoadingState extends OnRoomStates {}

class LeaveMicErrorState extends OnRoomStates {
  final String message;
  const LeaveMicErrorState({required this.message});
}

class LeaveMicSucssesState extends OnRoomStates {
  final String message;
  const LeaveMicSucssesState({required this.message});
}

class MuteMicLoadingState extends OnRoomStates {}

class MuteMicErrorState extends OnRoomStates {
  final String message;
  const MuteMicErrorState({required this.message});
}

class MuteMicSucssesState extends OnRoomStates {
  final String message;
  const MuteMicSucssesState({required this.message});
}

class UnMuteMicLoadingState extends OnRoomStates {}

class UnMuteMicErrorState extends OnRoomStates {
  final String message;
  const UnMuteMicErrorState({required this.message});
}

class UnMuteMicSucssesState extends OnRoomStates {
  final String message;
  const UnMuteMicSucssesState({required this.message});
}

class LockMicLoadingState extends OnRoomStates {}

class LockMicErrorState extends OnRoomStates {
  final String message;
  const LockMicErrorState({required this.message});
}

class LockMicSuccessState extends OnRoomStates {
  final String message;
  final int seatIndex;
  const LockMicSuccessState({required this.message, required this.seatIndex});
}

class UnLockMicLoadingState extends OnRoomStates {}

class UnLockMicErrorState extends OnRoomStates {
  final String message;
  const UnLockMicErrorState({required this.message});
}

class UnLockMicSuccessState extends OnRoomStates {
  final String message;
  final int seatIndex;

  const UnLockMicSuccessState({required this.message, required this.seatIndex});
}

class ChangeModeRoomLoadingState extends OnRoomStates {}

class ChangeModeRoomErrorState extends OnRoomStates {
  final String message;
  const ChangeModeRoomErrorState({required this.message});
}

class ChangeModeRoomSuccessState extends OnRoomStates {
  final String message;
  const ChangeModeRoomSuccessState({required this.message});
}

class RemoveChatRoomLoadingState extends OnRoomStates {}

class RemoveChatRoomErrorState extends OnRoomStates {
  final String message;
  const RemoveChatRoomErrorState({required this.message});
}

class RemoveChatRoomSuccessState extends OnRoomStates {}

class BanUserFromWritingLoadingState extends OnRoomStates {}

class BanUserFromWritingErrorState extends OnRoomStates {
  final String message;
  const BanUserFromWritingErrorState({required this.message});
}

class BanUserFromWritingSuccessState extends OnRoomStates {
  final String message;
  const BanUserFromWritingSuccessState({required this.message});
}

class SendPobUpLoadingState extends OnRoomStates {}

class SendPobUpErrorState extends OnRoomStates {
  final String message;
  const SendPobUpErrorState({required this.message});
}

class SendPobUpSuccessState extends OnRoomStates {
  final String message;
  const SendPobUpSuccessState({required this.message});
}

class HideRoomLoadingState extends OnRoomStates {}

class HideRoomErrorState extends OnRoomStates {
  final String message;
  const HideRoomErrorState({required this.message});
}

class HideRoomSuccessState extends OnRoomStates {
  final String message;
  const HideRoomSuccessState({required this.message});
}

class DisposeHideRoomLoadingState extends OnRoomStates {}

class DisposeHideRoomErrorState extends OnRoomStates {
  final String message;
  const DisposeHideRoomErrorState({required this.message});
}

class DisposeHideRoomSuccessState extends OnRoomStates {
  final String message;
  const DisposeHideRoomSuccessState({required this.message});
}

class SendYallowBannerLoadingState extends OnRoomStates {}

class SendYallowBannerErrorState extends OnRoomStates {
  final String message;
  const SendYallowBannerErrorState({required this.message});
}

class SendYallowBannerSuccessState extends OnRoomStates {
  final String message;
  const SendYallowBannerSuccessState({required this.message});
}

class MuteUserMicLoadingState extends OnRoomStates {}

class MuteUserMicErrorState extends OnRoomStates {
  final String message;
  const MuteUserMicErrorState({required this.message});
}

class MuteUserMicSuccessState extends OnRoomStates {
  final String message;
  const MuteUserMicSuccessState({required this.message});
}

class UnMuteUserMicLoadingState extends OnRoomStates {}

class UnMuteUserMicErrorState extends OnRoomStates {
  final String message;
  const UnMuteUserMicErrorState({required this.message});
}

class UnMuteUserMicSuccessState extends OnRoomStates {
  final String message;
  const UnMuteUserMicSuccessState({required this.message});
}

class ChangeGameModeRoomLoadingState extends OnRoomStates {}

class ChangeGameModeRoomSuccessState extends OnRoomStates {
  final String message;
  const ChangeGameModeRoomSuccessState({required this.message});
}

class ChangeGameModeRoomErrorState extends OnRoomStates {
  final String message;
  const ChangeGameModeRoomErrorState({required this.message});
}

class LockCommentsLoadingState extends OnRoomStates {}

class LockCommentsErrorState extends OnRoomStates {
  final String message;
  const LockCommentsErrorState({required this.message});
}

class LockCommentsSuccessState extends OnRoomStates {
  final String message;
  const LockCommentsSuccessState({required this.message});
}

class UnLockCommentsLoadingState extends OnRoomStates {}

class UnLockCommentsErrorState extends OnRoomStates {
  final String message;
  const UnLockCommentsErrorState({required this.message});
}

class UnLockCommentsSuccessState extends OnRoomStates {
  final String message;
  const UnLockCommentsSuccessState({required this.message});
}