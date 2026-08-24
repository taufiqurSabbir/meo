part of 'agency_bloc.dart';

abstract class BaseAgencyEvent extends Equatable {
  final BuildContext? context;
  const BaseAgencyEvent({this.context});
}
class AgencyReqInfoEvent extends BaseAgencyEvent {
  const AgencyReqInfoEvent({required super.context});

  @override
  List<Object?> get props => [];
}

class CancelAgencyEvent extends BaseAgencyEvent {
  const CancelAgencyEvent({required super.context});

  @override
  List<Object?> get props => [];
}
