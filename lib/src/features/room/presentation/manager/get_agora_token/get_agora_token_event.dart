part of 'get_agora_token_bloc.dart';

sealed class BaseGetAgoraTokenEvent extends Equatable {
  const BaseGetAgoraTokenEvent();
}
class GetAgoraTokenEvent extends BaseGetAgoraTokenEvent {
  final String roomId;
  final void Function() onTap;
  const GetAgoraTokenEvent( this.roomId,this.onTap);

  @override
  List<Object?> get props => [roomId,onTap];
}
