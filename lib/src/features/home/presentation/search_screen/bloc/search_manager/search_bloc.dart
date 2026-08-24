import 'dart:async';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/agency/agency.dart';
import 'package:general/src/features/home/data/model/search_model.dart';
import 'package:general/src/features/home/domain/home_use_case/search_use_case.dart';
import 'package:general/src/features/home/presentation/search_screen/bloc/search_manager/search_events.dart';
import 'package:general/src/features/home/presentation/search_screen/bloc/search_manager/search_states.dart';

class SearchBloc extends Bloc<SearchEvents, SearchStates> {
  final SearchUseCase searchUseCase;

  SearchBloc({
    required this.searchUseCase,
  }) : super(SearchStates(searchController: TextEditingController())) {
    on<SearchEvent>(search);
    on<UserSelectedEvent>(userSelect);
    on<SearchFriendsEvent>(friendsSearch);
    on<ChangeCurrentIndexEvent>(_changeCurrentIndexEvent);
  }

  FutureOr<void> search(SearchEvent event, Emitter<SearchStates> emit) async {
    if (event.loading ?? true) {
      emit(state.copyWith(reqState: RequestState.loading));
    }
    if (event.keyWord == '') {
      emit(state.copyWith(
          data: SearchModel(
              users: const [],
              rooms: const [],
              numberOfFriends: state.data?.numberOfFriends ?? 0),
          reqState: RequestState.idle));
    } else {
      final result = await searchUseCase(SearchParameter(
          keyWord: event.keyWord, isFriend: event.isFriend, page: event.page));
      result.fold(
        (l) => emit(state.copyWith(
            errorMsg: NetworkExceptions.getErrorMessage(l),
            reqState: RequestState.error)),
        (r) {
          emit(state.copyWith(data: r.data, reqState: RequestState.loaded));
        },
      );
    }
  }

  void _changeCurrentIndexEvent(
    ChangeCurrentIndexEvent event,
    Emitter<SearchStates> emit,
  ) =>
      emit(state.copyWith(currentIndex: event.currentIndex));

  FutureOr<void> friendsSearch(
      SearchFriendsEvent event, Emitter<SearchStates> emit) async {
    if (event.keyWord.isEmpty) {
      emit(state.copyWith(
        friendsList: null,
        reqStateFriends: RequestState.empty,
      ));

    }else{
      emit(state.copyWith(reqStateFriends: RequestState.loading));

      final result = await searchUseCase(
          SearchParameter(keyWord: event.keyWord, isFriend: true, page: '1'));
      result.fold(
            (l) => emit(state.copyWith(
            errorMsgFriends: NetworkExceptions.getErrorMessage(l),
            reqStateFriends: RequestState.error)),
            (r) {
          emit(state.copyWith(
              friendsList: r.data,
              reqStateFriends:
              handleLoadedResponse<List<UserEntity>>(r.data!.users)));
        },
      );
    }

  }

  FutureOr<void> userSelect(
      UserSelectedEvent event, Emitter<SearchStates> emit) {
    emit(state.copyWith(selectedUserId: event.userId));
  }

  void clear() {
    state.searchController.clear();
    state.selectedUserId = '';
    state.data?.users.clear();
    state.searchController.text = '';
  }
}
