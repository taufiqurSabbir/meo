import 'package:general/src/core/index.dart';
import 'package:general/src/features/home/domain/use_cases/fetch_live_rooms_uc.dart';
import 'package:general/src/features/home/home.dart';
part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final FetchRoomsUC _fetchRoomsUC;
  final FetchLiveRoomsUC _fetchLiveRoomsUC;

  HomeBloc(this._fetchRoomsUC, this._fetchLiveRoomsUC)
      : super(
          HomeState(
            popularScrollCtrl: ScrollController(),
            globalScrollCtrl: ScrollController(),
            followScrollCtrl: ScrollController(),
            friendsScrollCtrl: ScrollController(),
            filterScrollCtrl: ScrollController(),
            lastCreateScrollCtrl: ScrollController(),
            liveScrollCtrl: ScrollController(),
          ),
        ) {
    on<ChangeCurrentIndexEvent>(_changeCurrentIndexEvent);
    // [Hot]
    on<FetchPopularRoomsEvent>(_fetchPopularRoomsEvent);
    on<FilterPopularRoomsEvent>(_filterPopularRoomsEvent);
    on<FetchGlobalRoomsEvent>(_fetchGlobalRoomsEvent);
    on<FetchFollowRoomsEvent>(_fetchFollowRoomsEvent);
    on<FetchFriendsRoomsEvent>(_fetchFriendsRoomsEvent);
    on<FetchLastCreateRoomsEvent>(_fetchLastCreateRoomsEvent);
    on<FetchLiveRoomsEvent>(_fetchLiveRoomsEvent);

    on<PopularAddListenerEvent>(_popularAddListenerEvent);
    on<GlobalAddListenerEvent>(_globalAddListenerEvent);
    on<FollowLAddListenerEvent>(_followAddListenerEvent);
    on<FriendsLAddListenerEvent>(_friendsAddListenerEvent);
    on<FilterLAddListenerEvent>(_filterAddListenerEvent);
    on<LastCreateLAddListenerEvent>(_lastCreateAddListenerEvent);
    on<LiveAddListenerEvent>(_liveAddListenerEvent);

    on<PopularRemoveListenerEvent>(_popularRemoveListenerEvent);
    on<GlobalRemoveListenerEvent>(_globalRemoveListenerEvent);
    on<FollowRemoveListenerEvent>(_followRemoveListenerEvent);
    on<FriendsRemoveListenerEvent>(_friendsRemoveListenerEvent);
    on<FilterRemoveListenerEvent>(_filterRemoveListenerEvent);
    on<LastCreateRemoveListenerEvent>(_lastCreateRemoveListenerEvent);
    on<LiveRemoveListenerEvent>(_liveRemoveListenerEvent);
  }

  void _changeCurrentIndexEvent(
    ChangeCurrentIndexEvent event,
    Emitter<HomeState> emit,
  ) =>
      emit(state.copyWith(currentIndex: event.currentIndex));

  // [Live]
  Future<void> _fetchLiveRoomsEvent(
    FetchLiveRoomsEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (event.liveLoading == true) {
      emit(state.copyWith(reqStateLive: RequestState.loading));
    }

    if (event.isFirstPage == true) {
      emit(state.copyWith(liveCurrentPage: 1));
    }

    final result = await _fetchLiveRoomsUC(
      RoomsParameterUC(
        currentPage: state.liveCurrentPage,
      ),
    );

    result.fold(
      (left) => emit(
        state.copyWith(
          reqStateLive: handleErrorResponse(left),
        ),
      ),
      (right) async {
        emit(
          state.copyWith(
            reqStateLive: handleLoadedResponse<List<RoomEntity>>(right.data),
            liveLastPage: right.paginates?.lastPage,
            live: handlePaginationResponse<RoomEntity>(
              result: right.data,
              currentList: state.live,
              currentPage: state.liveCurrentPage,
            ),
          ),
        );
      },
    );
  }

  // [Popular]
  Future<void> _fetchPopularRoomsEvent(
    FetchPopularRoomsEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (event.popularLoading == true) {
      emit(state.copyWith(reqStateGlobal: RequestState.loading));
    }

    if (event.isFirstPage == true) {
      emit(state.copyWith(popularCurrentPage: 1));
    }
    final result = await _fetchRoomsUC(
      RoomsParameterUC(
        type: TypeGetRooms.popular,
        countryId: event.popularCountryId,
        currentPage: state.popularCurrentPage,
      ),
    );
    result.fold(
      (left) => emit(state.copyWith(
        reqStatePopular: handleErrorResponse(left),
      )),
      (right) {
        emit(
          state.copyWith(
            reqStatePopular: handleLoadedResponse<List<RoomEntity>>(right.data),
            popularLastPage: right.paginates?.lastPage,
            popular: handlePaginationResponse<RoomEntity>(
              result: right.data,
              currentList: state.popular,
              currentPage: state.popularCurrentPage,
            ),
          ),
        );
      },
    );
  }

  Future<void> _filterPopularRoomsEvent(
    FilterPopularRoomsEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (event.isLoaging != false) {
      emit(state.copyWith(reqStateFilter: RequestState.loading));
    }
    emit(state.copyWith(
      filterCountryId: event.popularCountryId,
    ));

    final result = await _fetchRoomsUC(
      RoomsParameterUC(
        type: TypeGetRooms.popular,
        countryId: event.popularCountryId,
        currentPage: state.filterCurrentPage,
      ),
    );
    result.fold(
      (left) => emit(state.copyWith(
        reqStateFilter: handleErrorResponse(left),
      )),
      (right) {
        emit(
          state.copyWith(
            reqStateFilter: handleLoadedResponse<List<RoomEntity>>(right.data),
            filterLastPage: right.paginates?.lastPage,
            filteredRooms: handlePaginationResponse<RoomEntity>(
              result: right.data,
              currentList: state.filteredRooms,
              currentPage: state.filterCurrentPage,
            ),
          ),
        );
      },
    );
  }

  Future<void> _fetchGlobalRoomsEvent(
    FetchGlobalRoomsEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (event.globalLoading == true) {
      emit(state.copyWith(reqStateGlobal: RequestState.loading));
    }

    if (event.isFirstPage == true) {
      emit(state.copyWith(globalCurrentPage: 1));
    }
    final result = await _fetchRoomsUC(
      RoomsParameterUC(
        type: TypeGetRooms.global,
        countryId: event.globalCountryId,
        currentPage: state.globalCurrentPage,
      ),
    );
    result.fold(
      (left) => emit(state.copyWith(
        reqStateGlobal: handleErrorResponse(left),
        countryId: event.globalCountryId,
      )),
      (right) {
        emit(
          state.copyWith(
            reqStateGlobal: handleLoadedResponse<List<RoomEntity>>(right.data),
            globalLastPage: right.paginates?.lastPage,
            countryId: event.globalCountryId,
            global: handlePaginationResponse<RoomEntity>(
              result: right.data,
              currentList: state.global,
              currentPage: state.globalCurrentPage,
            ),
          ),
        );
      },
    );
  }

  Future<void> _fetchFollowRoomsEvent(
    FetchFollowRoomsEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (event.followLoading == true) {
      emit(state.copyWith(reqStateFollow: RequestState.loading));
    }
    final result = await _fetchRoomsUC(
      RoomsParameterUC(
        type: TypeGetRooms.following,
        currentPage: state.followCurrentPage,
      ),
    );
    result.fold(
      (left) => emit(state.copyWith(reqStateFollow: handleErrorResponse(left))),
      (right) => emit(
        state.copyWith(
          reqStateFollow: handleLoadedResponse<List<RoomEntity>>(right.data),
          globalLastPage: right.paginates?.lastPage,
          follow: handlePaginationResponse<RoomEntity>(
            result: right.data,
            currentList: state.follow,
            currentPage: state.followCurrentPage,
          ),
        ),
      ),
    );
  }

  Future<void> _fetchLastCreateRoomsEvent(
    FetchLastCreateRoomsEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (event.lastCreateLoading == true) {
      emit(state.copyWith(reqStateLastCreate: RequestState.loading));
    }
    final result = await _fetchRoomsUC(
      RoomsParameterUC(
        type: TypeGetRooms.lastCreate,
        currentPage: state.lastCreateCurrentPage,
      ),
    );
    result.fold(
      (left) => emit(state.copyWith(
        reqStateLastCreate: handleErrorResponse(left),
      )),
      (right) => emit(
        state.copyWith(
          reqStateLastCreate:
              handleLoadedResponse<List<RoomEntity>>(right.data),
          lastCreateLastPage: right.paginates?.lastPage,
          lastCreate: handlePaginationResponse<RoomEntity>(
            result: right.data,
            currentList: state.lastCreate,
            currentPage: state.lastCreateLastPage,
          ),
        ),
      ),
    );
  }

  // [Friends]
  Future<void> _fetchFriendsRoomsEvent(
    FetchFriendsRoomsEvent event,
    Emitter<HomeState> emit,
  ) async {
    final result = await _fetchRoomsUC(
      RoomsParameterUC(
        type: TypeGetRooms.friends,
        currentPage: state.friendsCurrentPage,
      ),
    );
    result.fold(
      (left) =>
          emit(state.copyWith(reqStateFriends: handleErrorResponse(left))),
      (right) {
        emit(
          state.copyWith(
            reqStateFriends: handleLoadedResponse<List<RoomEntity>>(right.data),
            friendsLastPage: right.paginates?.lastPage,
            friends: handlePaginationResponse<RoomEntity>(
              result: right.data,
              currentList: state.friends,
              currentPage: state.friendsCurrentPage,
            ),
          ),
        );
      },
    );
  }

  void _listenerPopularRooms() {
    handleScrollListener(
      controller: state.popularScrollCtrl,
      currentPage: state.popularCurrentPage,
      lastPage: state.popularLastPage,
      fun: () {
        final int currentPage = state.popularCurrentPage + 1;
        emit(state.copyWith(popularCurrentPage: currentPage));
        add(const FetchPopularRoomsEvent(popularLoading: false));
      },
    );
  }

  void _listenerFriendsRooms() {
    handleScrollListener(
      controller: state.friendsScrollCtrl,
      currentPage: state.friendsCurrentPage,
      lastPage: state.friendsLastPage,
      fun: () {
        final int currentPage = state.friendsCurrentPage + 1;
        emit(state.copyWith(friendsCurrentPage: currentPage));
        add(const FetchFriendsRoomsEvent(friendsLoading: false));
      },
    );
  }

  void _listenerFilterRooms() {
    handleScrollListener(
      controller: state.filterScrollCtrl,
      currentPage: state.filterCurrentPage,
      lastPage: state.filterLastPage,
      fun: () {
        final int currentPage = state.filterCurrentPage + 1;
        emit(state.copyWith(filterCurrentPage: currentPage));
        add(FilterPopularRoomsEvent(
          popularCountryId: state.filterCountryId,
          isLoaging: false,
        ));
      },
    );
  }

  void _listenerLastCreateRooms() {
    handleScrollListener(
      controller: state.lastCreateScrollCtrl,
      currentPage: state.lastCreateCurrentPage,
      lastPage: state.lastCreateLastPage,
      fun: () {
        final int currentPage = state.lastCreateCurrentPage + 1;
        emit(state.copyWith(lastCreateCurrentPage: currentPage));
        add(const FetchLastCreateRoomsEvent());
      },
    );
  }

  void _listenerGlobalRooms() {
    handleScrollListener(
      controller: state.globalScrollCtrl,
      currentPage: state.globalCurrentPage,
      lastPage: state.globalLastPage,
      fun: () {
        final int currentPage = state.globalCurrentPage + 1;
        emit(state.copyWith(globalCurrentPage: currentPage));
        add(const FetchGlobalRoomsEvent(globalLoading: false));
      },
    );
  }

  void _listenerFollowRooms() {
    handleScrollListener(
      controller: state.followScrollCtrl,
      currentPage: state.followCurrentPage,
      lastPage: state.followLastPage,
      fun: () {
        final int currentPage = state.followCurrentPage + 1;
        emit(state.copyWith(followCurrentPage: currentPage));
        add(const FetchFollowRoomsEvent(followLoading: false));
      },
    );
  }

  void _followAddListenerEvent(
    FollowLAddListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final followScrollCtrl = state.followScrollCtrl
      ..addListener(_listenerFollowRooms);
    emit(state.copyWith(followScrollCtrl: followScrollCtrl));
  }

  void _friendsAddListenerEvent(
    FriendsLAddListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final friendsScrollCtrl = state.friendsScrollCtrl
      ..addListener(_listenerFriendsRooms);
    emit(state.copyWith(friendsScrollCtrl: friendsScrollCtrl));
  }

  void _filterAddListenerEvent(
    FilterLAddListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final filterScrollCtrl = state.filterScrollCtrl
      ..addListener(_listenerFilterRooms);
    emit(state.copyWith(filterScrollCtrl: filterScrollCtrl));
  }

  void _lastCreateAddListenerEvent(
    LastCreateLAddListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final lastCreateScrollCtrl = state.lastCreateScrollCtrl
      ..addListener(_listenerLastCreateRooms);
    emit(state.copyWith(lastCreateScrollCtrl: lastCreateScrollCtrl));
  }

  void _popularAddListenerEvent(
    PopularAddListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final hotScrollCtrl = state.popularScrollCtrl
      ..addListener(_listenerPopularRooms);
    emit(state.copyWith(popularScrollCtrl: hotScrollCtrl));
  }

  void _globalAddListenerEvent(
    GlobalAddListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final pkScrollCtrl = state.globalScrollCtrl
      ..addListener(_listenerGlobalRooms);
    emit(state.copyWith(globalScrollCtrl: pkScrollCtrl));
  }

  void _globalRemoveListenerEvent(
    GlobalRemoveListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final hotScrollCtrl = state.globalScrollCtrl
      ..removeListener(_listenerGlobalRooms);
    emit(state.copyWith(globalScrollCtrl: hotScrollCtrl));
  }

  void _friendsRemoveListenerEvent(
    FriendsRemoveListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final friendsScrollCtrl = state.friendsScrollCtrl
      ..removeListener(_listenerFriendsRooms);
    emit(state.copyWith(friendsScrollCtrl: friendsScrollCtrl));
  }

  void _filterRemoveListenerEvent(
    FilterRemoveListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final filterScrollCtrl = state.filterScrollCtrl
      ..removeListener(_listenerFilterRooms);
    emit(state.copyWith(
        filterScrollCtrl: filterScrollCtrl,
        filterCountryId: 0,
        filterCurrentPage: 1,
        filteredRooms: [],
        filterLastPage: -1));
  }

  void _lastCreateRemoveListenerEvent(
    LastCreateRemoveListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final lastCreateScrollCtrl = state.lastCreateScrollCtrl
      ..removeListener(_listenerLastCreateRooms);
    emit(state.copyWith(lastCreateScrollCtrl: lastCreateScrollCtrl));
  }

  void _popularRemoveListenerEvent(
    PopularRemoveListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final pkScrollCtrl = state.popularScrollCtrl
      ..removeListener(_listenerGlobalRooms);
    emit(state.copyWith(popularScrollCtrl: pkScrollCtrl));
  }

  void _followRemoveListenerEvent(
    FollowRemoveListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final followScrollCtrl = state.followScrollCtrl
      ..removeListener(_listenerFollowRooms);
    emit(state.copyWith(followScrollCtrl: followScrollCtrl));
  }

  void _listenerLiveRooms() {
    handleScrollListener(
      controller: state.liveScrollCtrl,
      currentPage: state.liveCurrentPage,
      lastPage: state.liveLastPage,
      fun: () {
        final int currentPage = state.liveCurrentPage + 1;
        emit(state.copyWith(liveCurrentPage: currentPage));
        add(const FetchLiveRoomsEvent(liveLoading: false));
      },
    );
  }

  void _liveAddListenerEvent(
    LiveAddListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final liveScrollCtrl = state.liveScrollCtrl
      ..addListener(_listenerLiveRooms);
    emit(state.copyWith(liveScrollCtrl: liveScrollCtrl));
  }

  void _liveRemoveListenerEvent(
    LiveRemoveListenerEvent event,
    Emitter<HomeState> emit,
  ) {
    final liveScrollCtrl = state.liveScrollCtrl
      ..removeListener(_listenerLiveRooms);
    emit(state.copyWith(liveScrollCtrl: liveScrollCtrl));
  }
}
