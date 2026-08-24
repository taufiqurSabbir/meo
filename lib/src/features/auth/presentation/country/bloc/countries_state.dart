part of 'countries_bloc.dart';

class CountriesState extends Equatable {
  final RequestState requestState;
  final RequestState requestStateCountryLink;
  final String countryId;
  final String countryLink;
  final List<CountryEntity> countries;
  final TextEditingController controller, controllerEditInfo;
  final CountryEntity? countryEntity,
      countryEntityHot,
      countryEntityRelated,
      countryEntityNearby,
      countryEntityEditInfo;
  final bool isShowMore;

  const CountriesState({
    this.requestState = RequestState.idle,
    this.requestStateCountryLink = RequestState.idle,
    this.countries = const [],
    required this.controller,
    required this.controllerEditInfo,
    this.countryEntity,
    this.countryEntityHot,
    this.countryEntityRelated,
    this.countryEntityNearby,
    this.countryEntityEditInfo,
    this.isShowMore = false,
    this.countryId = '',
    this.countryLink = '',
  });

  CountriesState copyWith({
    RequestState? requestState,
    RequestState? requestStateCountryLink,
    List<CountryEntity>? countries,
    List<CountryEntity>? countries2,
    String? controller,
    String? countryId,
    String? countryLink,
    String? controllerEditInfo,
    CountryEntity? countryEntity,
    CountryEntity? countryEntityHot,
    CountryEntity? countryEntityRelated,
    CountryEntity? countryEntityNearby,
    CountryEntity? countryEntityEditInfo,
    bool isNullCountry = false,
    bool isNullCountryGlobal = false,
    bool isNullCountryPopular = false,
    bool isNullCountryFollowing = false,
    bool? isShowMore,
  }) {
    return CountriesState(
      countryId: countryId ?? this.countryId,
      countryLink: countryLink ?? this.countryLink,
      requestState: requestState ?? this.requestState,
      requestStateCountryLink: requestStateCountryLink ?? this.requestStateCountryLink,
      countries: countries ?? this.countries,
      controller: this.controller.copyWith(text: controller),
      controllerEditInfo:
          this.controllerEditInfo.copyWith(text: controllerEditInfo),
      countryEntity: isNullCountry ? null : countryEntity ?? this.countryEntity,
      countryEntityRelated: isNullCountryGlobal
          ? null
          : countryEntityRelated ?? this.countryEntityRelated,
      countryEntityHot: isNullCountryPopular
          ? null
          : countryEntityHot ?? this.countryEntityHot,
      countryEntityNearby: isNullCountryFollowing
          ? null
          : countryEntityNearby ?? this.countryEntityNearby,
      countryEntityEditInfo:
          countryEntityEditInfo ?? this.countryEntityEditInfo,
      isShowMore: isShowMore ?? this.isShowMore,
    );
  }

  @override
  List<Object?> get props => [
        requestState,requestStateCountryLink,
        isShowMore,
        countries,
        controller,
        countryEntity,
        countryEntityHot,
        countryEntityRelated,
        countryEntityEditInfo,
        controllerEditInfo,
        countryId,
        countryLink
      ];
}
