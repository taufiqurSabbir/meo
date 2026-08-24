import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/room_live/compnents/messages/controller/messages_model.dart';



class MessagesState extends Equatable {
 final List<ChatMessage> messages;
 final ScrollController? scrollController;
 final RequestState requestState;
 final String? errorMessage;

 const MessagesState({
  this.messages = const [],
  this.scrollController,
  this.requestState = RequestState.idle,
  this.errorMessage,
 });

 MessagesState copyWith({
  List<ChatMessage>? messages,
  ScrollController? scrollController,
  RequestState? requestState,
  String? errorMessage,
 }) {
  return MessagesState(
   messages: messages ?? this.messages,
   scrollController: scrollController ?? this.scrollController,
   requestState: requestState ?? this.requestState,
   errorMessage: errorMessage ?? this.errorMessage,
  );
 }

 @override
 List<Object?> get props => [
  messages,
  scrollController,
  requestState,
  errorMessage,
 ];
}

// class MessagesInitial extends MessagesState {}
//
// class MessagesLoaded extends MessagesState {
//   final List<ChatMessage> messages;
//   final ScrollController? scrollController;
//   const MessagesLoaded(this.messages, {this.scrollController});
//
//   @override
//   List<Object?> get props => [messages, scrollController];
// }
