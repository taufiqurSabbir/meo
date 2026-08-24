import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'get_hosts_agency_record_event.dart';
part 'get_hosts_agency_record_state.dart';

class GetHostsAgencyRecordBloc extends Bloc<GetHostsAgencyRecordEvent, GetHostsAgencyRecordState> {
  GetHostsAgencyRecordBloc() : super(GetHostsAgencyRecordInitial()) {
    on<GetHostsAgencyRecordEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
