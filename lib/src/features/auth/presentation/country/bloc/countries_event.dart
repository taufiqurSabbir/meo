part of 'countries_bloc.dart';

sealed class CountriesEvent extends Equatable {
  final CountryEntity? countryEntity,
      countryEntityEditInfo,
      countryEntityNearby,
      countryEntityHot,
      countryEntityRelated;

  const CountriesEvent({
    this.countryEntity,
    this.countryEntityEditInfo,
    this.countryEntityNearby,
    this.countryEntityRelated,
    this.countryEntityHot,
  });

  @override
  List<Object?> get props =>
      [
        countryEntity,
        countryEntityEditInfo,
        countryEntityNearby,
        countryEntityRelated,
        countryEntityHot,
      ];
}

final class FetchCountriesEvent extends CountriesEvent {
  final bool? isLoading;

  const FetchCountriesEvent({this.isLoading = true});
}

final class FetchCountryLink extends CountriesEvent {
  final int countryId;
final BuildContext context;
  const FetchCountryLink( this.countryId, this.context);
}

final class SelectedCountryEvent extends CountriesEvent {
  final String countryId;

  const SelectedCountryEvent({
    super.countryEntity,
    required this.countryId,
    super.countryEntityNearby,
  });
}

final class SelectedEditInfoCountryEvent extends CountriesEvent {
  const SelectedEditInfoCountryEvent({
    super.countryEntityEditInfo,
  });
}

final class SelectedCountryFollowingEvent extends CountriesEvent {
  const SelectedCountryFollowingEvent({
    super.countryEntityNearby,
  });
}

final class SelectedCountryPopularEvent extends CountriesEvent {
  const SelectedCountryPopularEvent({
    super.countryEntityHot,
  });
}

final class SelectedCountryGlobalEvent extends CountriesEvent {
  const SelectedCountryGlobalEvent({
    super.countryEntityRelated,
  });
}

final class UnSelectedCountryRelatedEvent extends CountriesEvent {
  const UnSelectedCountryRelatedEvent();
}

final class UnSelectedCountryNearbyEvent extends CountriesEvent {
  const UnSelectedCountryNearbyEvent();
}

final class UnSelectedCountryHotEvent extends CountriesEvent {
  const UnSelectedCountryHotEvent();
}

final class UnSelectedCountryEvent extends CountriesEvent {
  const UnSelectedCountryEvent();
}

final class ShowAllCountryEvent extends CountriesEvent {
  final bool showAll;

  const ShowAllCountryEvent({
    required this.showAll,
  });
}
