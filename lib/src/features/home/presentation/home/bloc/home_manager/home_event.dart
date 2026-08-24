part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  final bool lastCreateLoading,
      popularLoading,
      globalLoading,
      followLoading,
      liveLoading,
      friendsLoading;

  final int currentIndex, myRoomTabControllerIndex;
  final int popularIndex;
  final int globalIndex;
  final int followIndex;
  final int friendsIndex;
  final int liveIndex;

  const HomeEvent({
    this.popularLoading = true,
    this.liveLoading = true,
    this.globalLoading = true,
    this.followLoading = true,
    this.friendsLoading = true,
    this.lastCreateLoading = true,
    this.currentIndex = 1,
    this.popularIndex = 0,
    this.globalIndex = 0,
    this.followIndex = 0,
    this.friendsIndex = 0,
    this.liveIndex = 0,
    this.myRoomTabControllerIndex = 0,
  });
  @override
  List<Object?> get props => [
        popularLoading,
        globalLoading,
        followLoading,
        liveLoading,
        currentIndex,
      ];
}

final class FetchPopularRoomsEvent extends HomeEvent {
  final bool? isFirstPage;
  final int? popularCountryId;
  const FetchPopularRoomsEvent(
      {super.popularLoading, this.popularCountryId, this.isFirstPage});
}

final class FilterPopularRoomsEvent extends HomeEvent {
  final int? popularCountryId;
  final bool? isLoaging;

  const FilterPopularRoomsEvent({this.popularCountryId, this.isLoaging});
}

final class FetchLiveRoomsEvent extends HomeEvent {
  final bool? isFirstPage;
  const FetchLiveRoomsEvent({super.liveLoading, this.isFirstPage});
}

final class FetchGlobalRoomsEvent extends HomeEvent {
  final int? globalCountryId;
  final bool? isFirstPage;
  const FetchGlobalRoomsEvent(
      {super.globalLoading, this.globalCountryId, this.isFirstPage});
}

final class FetchFollowRoomsEvent extends HomeEvent {
  const FetchFollowRoomsEvent({super.followLoading});
}

final class FetchLastCreateRoomsEvent extends HomeEvent {
  const FetchLastCreateRoomsEvent({super.lastCreateLoading});
}

final class FetchFriendsRoomsEvent extends HomeEvent {
  const FetchFriendsRoomsEvent({super.friendsLoading});
}

final class PopularAddListenerEvent extends HomeEvent {
  const PopularAddListenerEvent();
}

final class GlobalAddListenerEvent extends HomeEvent {
  const GlobalAddListenerEvent();
}

final class FollowLAddListenerEvent extends HomeEvent {
  const FollowLAddListenerEvent();
}

final class LastCreateLAddListenerEvent extends HomeEvent {
  const LastCreateLAddListenerEvent();
}

final class FriendsLAddListenerEvent extends HomeEvent {
  const FriendsLAddListenerEvent();
}

final class FilterLAddListenerEvent extends HomeEvent {
  const FilterLAddListenerEvent();
}

final class PopularRemoveListenerEvent extends HomeEvent {
  const PopularRemoveListenerEvent();
}

final class GlobalRemoveListenerEvent extends HomeEvent {
  const GlobalRemoveListenerEvent();
}

final class FollowRemoveListenerEvent extends HomeEvent {
  const FollowRemoveListenerEvent();
}

final class LastCreateRemoveListenerEvent extends HomeEvent {
  const LastCreateRemoveListenerEvent();
}

final class FriendsRemoveListenerEvent extends HomeEvent {
  const FriendsRemoveListenerEvent();
}

final class FilterRemoveListenerEvent extends HomeEvent {
  const FilterRemoveListenerEvent();
}

final class ChangeCurrentIndexEvent extends HomeEvent {
  const ChangeCurrentIndexEvent({super.currentIndex});
}

final class LiveAddListenerEvent extends HomeEvent {
  const LiveAddListenerEvent();
}

final class LiveRemoveListenerEvent extends HomeEvent {
  const LiveRemoveListenerEvent();
}
