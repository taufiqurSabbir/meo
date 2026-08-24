import 'package:equatable/equatable.dart';

abstract class SearchEvents extends Equatable{
  final int currentIndex;
const SearchEvents(  {this.currentIndex = 0});
  @override
  List<Object?> get props => [
    currentIndex,
  ];
}

class SearchEvent extends SearchEvents {
  final String keyWord;
  final bool? isFriend;
  final String? page;
  final bool? loading;


  const SearchEvent({required this.keyWord, this.isFriend, this.page, this.loading});

  @override
  List<Object?> get props => [keyWord,isFriend,page, loading];
}

class SearchFriendsEvent extends SearchEvents {
  final String keyWord;

  const SearchFriendsEvent({required this.keyWord});

  @override
  List<Object?> get props => [keyWord];
}

class ToggleSearchContainerVisibility extends SearchEvents {
  final bool isVisible;

  const ToggleSearchContainerVisibility(this.isVisible);

  @override
  List<Object?> get props => [isVisible];
}

class UserSelectedEvent extends SearchEvents {
  final String userId;

  const UserSelectedEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}


final class ChangeCurrentIndexEvent extends SearchEvents {
  const ChangeCurrentIndexEvent({super.currentIndex});
}


