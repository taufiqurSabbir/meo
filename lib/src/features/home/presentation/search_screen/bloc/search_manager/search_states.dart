import '../../../../../../core/index.dart';
import '../../../../data/model/search_model.dart';



class SearchStates extends Equatable {
  final SearchModel? data;
  final String errorMsg;
  final RequestState reqState;

  final SearchModel? friendsList;
  final String errorMsgFriends;
  final RequestState reqStateFriends;
  final TextEditingController searchController;
  final int currentIndex;
   String? selectedUserId;
  final bool isVIPRequestSuccess;
   SearchStates({
     this.currentIndex = 0,
    this.friendsList,
    this.data,
    this.selectedUserId,
    this.isVIPRequestSuccess = false,
    required this.searchController,
    this.errorMsg = '',
    this.errorMsgFriends = '',
    this.reqState = RequestState.idle,
    this.reqStateFriends = RequestState.idle,
  });

  SearchStates copyWith({
    int? currentIndex,
    SearchModel? data,
    String? searchController,
    String? selectedUserId,
    bool? isVIPRequestSuccess,
    String? errorMsg,
    RequestState? reqState,
    SearchModel? friendsList,
    String? errorMsgFriends,
    RequestState? reqStateFriends,
  }) {
    var searchStates = SearchStates(
      currentIndex: currentIndex ?? this.currentIndex,
      data: data ?? this.data,
      friendsList: friendsList ?? this.friendsList,
      errorMsgFriends: errorMsgFriends ?? this.errorMsgFriends,
      reqStateFriends: reqStateFriends ?? this.reqStateFriends,
      selectedUserId: selectedUserId ?? this.selectedUserId,
      isVIPRequestSuccess: isVIPRequestSuccess ?? this.isVIPRequestSuccess,
      searchController: this.searchController.copyWith(text: searchController),
      errorMsg: errorMsg ?? this.errorMsg,
      reqState: reqState ?? this.reqState,
    );
    return searchStates;
  }

  @override
  List<Object?> get props => [
    data,
    errorMsg,
    reqState,
    searchController,
    reqStateFriends,
    friendsList,
    errorMsgFriends,
    currentIndex,
  ];
}