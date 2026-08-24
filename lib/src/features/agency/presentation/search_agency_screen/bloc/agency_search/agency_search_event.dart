part of 'agency_search_bloc.dart';

abstract class BaseAgencySearchEvent extends Equatable {
  const BaseAgencySearchEvent();

  @override
  List<Object?> get props => [];
}

class FetchFixedAgencyEvent extends BaseAgencySearchEvent {
  final String id;

  const FetchFixedAgencyEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class FetchRegularAgencyEvent extends BaseAgencySearchEvent {
  final String id;

  const FetchRegularAgencyEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class ResetAgencyEvent extends BaseAgencySearchEvent {}

class FetchFormListEvent extends BaseAgencySearchEvent {
  final String type;
  final BuildContext context;

  const FetchFormListEvent({required this.context, this.type = ''});

  @override
  List<Object?> get props => [type, context];
}
