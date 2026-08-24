import 'package:general/src/core/index.dart';
import 'package:general/src/core/widgets/loading_dialog_widget.dart';
import 'package:general/src/features/auth/auth.dart';

part 'countries_event.dart';

part 'countries_state.dart';

class CountriesBloc extends Bloc<CountriesEvent, CountriesState> {
  final FetchCountriesUc _fetchCountriesUc;
  final FetchCountryLinkUc _fetchCountryLinkUc;

  CountriesBloc(this._fetchCountriesUc, this._fetchCountryLinkUc)
      : super(
          CountriesState(
            controller: TextEditingController(),
            controllerEditInfo: TextEditingController(),
          ),
        ) {
    on<FetchCountriesEvent>(_fetchCountriesEvent);
    on<FetchCountryLink>(_fetchCountryLink);
    on<SelectedCountryEvent>(_selectCountryEvent);
    on<SelectedEditInfoCountryEvent>(_selectedEditInfoCountryEvent);

    on<SelectedCountryPopularEvent>(_selectedCountryPopular);
    on<SelectedCountryGlobalEvent>(_selectedCountryGlobal);
    on<SelectedCountryFollowingEvent>(_selectedCountryFollowing);

    on<UnSelectedCountryEvent>(_unSelectCountryEvent);

    on<UnSelectedCountryHotEvent>(_unselectedCountryPopular);
    on<UnSelectedCountryRelatedEvent>(_unselectedCountryGlobal);
    on<UnSelectedCountryNearbyEvent>(_unselectedCountryFollowing);
    on<ShowAllCountryEvent>(_showAllCountryEvent);
  }

  // Events
  Future<void> _showAllCountryEvent(
    ShowAllCountryEvent event,
    Emitter<CountriesState> emit,
  ) async {
    emit(state.copyWith(isShowMore: event.showAll));
  }

  Future<void> _fetchCountriesEvent(
    FetchCountriesEvent event,
    Emitter<CountriesState> emit,
  ) async {
    if (event.isLoading == true) {
      emit(state.copyWith(requestState: RequestState.loading));
    }

    final result = await _fetchCountriesUc();
    result.fold(
      (left) {
        emit(state.copyWith(requestState: RequestState.error));
      },
      (right) {
        isAuthenticated = true;
        emit(
          state.copyWith(
            requestState: RequestState.loaded,
            countries: right.data,
            countries2: right.data,
          ),
        );
        add(const UnSelectedCountryEvent());
      },
    );
  }

  Future<void> _fetchCountryLink(
    FetchCountryLink event,
    Emitter<CountriesState> emit,
  ) async {
    showCustomLoadingDialog(event.context);
    emit(state.copyWith(requestStateCountryLink: RequestState.loading));
    final result = await _fetchCountryLinkUc(event.countryId);
    result.fold(
      (left) {
        Navigator.pop(event.context);
        emit(state.copyWith(requestStateCountryLink: RequestState.error));
      },
      (right) {
        Navigator.pop(event.context);
        Navigator.pushNamed(
          event.context,
          Routes.webViewEvents,
          arguments: {
            'url': right.data,
            'type': 'events',
          },
        );

        emit(
          state.copyWith(
            requestStateCountryLink: RequestState.loaded,
            countryLink: right.data,
          ),
        );
      },
    );
  }

  void _selectCountryEvent(
    SelectedCountryEvent event,
    Emitter<CountriesState> emit,
  ) =>
      emit(
        state.copyWith(
            countryEntity: event.countryEntity,
            countryId: event.countryId,
            controller: event.countryEntity?.name,
            countryEntityNearby: event.countryEntityNearby),
      );

  void _selectedCountryFollowing(
    SelectedCountryFollowingEvent event,
    Emitter<CountriesState> emit,
  ) =>
      emit(
        state.copyWith(
          countryEntityNearby: event.countryEntityNearby,
        ),
      );

  void _selectedCountryPopular(
    SelectedCountryPopularEvent event,
    Emitter<CountriesState> emit,
  ) {
    Methods.printLog(event.countryEntityHot.toString());
    emit(
      state.copyWith(
        countryEntityHot: event.countryEntityHot,
      ),
    );
  }

  void _selectedCountryGlobal(
    SelectedCountryGlobalEvent event,
    Emitter<CountriesState> emit,
  ) {
    emit(
      state.copyWith(
        countryEntityRelated: event.countryEntityRelated,
      ),
    );
  }

  void _selectedEditInfoCountryEvent(
    SelectedEditInfoCountryEvent event,
    Emitter<CountriesState> emit,
  ) {
    emit(
      state.copyWith(
        countryEntityEditInfo: event.countryEntityEditInfo,
        controllerEditInfo: event.countryEntityEditInfo?.name,
      ),
    );
  }

  void _unSelectCountryEvent(
    UnSelectedCountryEvent event,
    Emitter<CountriesState> emit,
  ) =>
      emit(state.copyWith(isNullCountry: true));

  void _unselectedCountryPopular(
    UnSelectedCountryHotEvent event,
    Emitter<CountriesState> emit,
  ) =>
      emit(state.copyWith(isNullCountryPopular: true));

  void _unselectedCountryFollowing(
    UnSelectedCountryNearbyEvent event,
    Emitter<CountriesState> emit,
  ) =>
      emit(state.copyWith(isNullCountryFollowing: true));

  void _unselectedCountryGlobal(
    UnSelectedCountryRelatedEvent event,
    Emitter<CountriesState> emit,
  ) =>
      emit(state.copyWith(isNullCountryGlobal: true));
}
