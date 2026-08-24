
import '../reels_viewer.dart';

class ReelViewerState extends Equatable {
  final bool isPlaying;
  final int activeReelIndex;
  final ReelsType reelsType;

  const ReelViewerState(
      {this.isPlaying = true, this.activeReelIndex = 0, this.reelsType = ReelsType
          .forYou});

  ReelViewerState copyWith(
      {bool? isPlaying, int? activeReelIndex, ReelsType? reelsType}) {
    return ReelViewerState(
        isPlaying: isPlaying ?? this.isPlaying,
        activeReelIndex: activeReelIndex ?? this.activeReelIndex,
        reelsType: reelsType ?? this.reelsType
    );
  }

  @override
  List<Object> get props => [isPlaying, activeReelIndex, reelsType];
}
