part of 'get_hosts_agency_record_bloc.dart';

sealed class GetHostsAgencyRecordState extends Equatable {
  const GetHostsAgencyRecordState();
}

final class GetHostsAgencyRecordInitial extends GetHostsAgencyRecordState {
  @override
  List<Object> get props => [];
}
