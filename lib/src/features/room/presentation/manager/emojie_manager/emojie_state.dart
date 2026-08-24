import 'package:general/src/features/room/data/model/emoji_model.dart';
import 'package:equatable/equatable.dart';

abstract class EmojieStates extends Equatable {
  const EmojieStates();

  @override
  List<Object?> get props => [];
}

class EmojieInitialState extends EmojieStates {
  const EmojieInitialState();
}

class GetEmojieLoadingState extends EmojieStates {}

class GetEmojieErrorState extends EmojieStates {
  final String message;
  const GetEmojieErrorState({required this.message});
}

class GetEmojieSucssesState extends EmojieStates {
  final List<EmojiModel> data;
  const GetEmojieSucssesState({required this.data});
}
