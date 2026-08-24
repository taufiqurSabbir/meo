part of 'make_like_bloc.dart';


abstract class BaseMakeLikeEvent extends Equatable {
  const BaseMakeLikeEvent();

  @override
  List<Object?> get props => [];
}

class MakeLikeEvent extends BaseMakeLikeEvent {
  final String reelId;

  const MakeLikeEvent(this.reelId);

  @override
  List<Object?> get props => [reelId];
}
