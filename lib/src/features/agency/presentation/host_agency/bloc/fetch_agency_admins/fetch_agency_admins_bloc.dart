import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/features/agency/domain/entity/agency_more_info_entity.dart';
import 'package:general/src/features/agency/domain/use_case/fetch_more_info_agency.dart';

part 'fetch_agency_admins_event.dart';
part 'fetch_agency_admins_state.dart';

class FetchAgencyAdminsBloc extends Bloc<FetchAgencyAdminsEvent, FetchAgencyAdminsState> {

  final   FetchAgencyAdminsUC useCase;

  FetchAgencyAdminsBloc(this.useCase) : super(const FetchAgencyAdminsState()) {


    on<FetchAdminsForMonthEvent>((event, emit) async {
      emit(state.copyWith(requestState: RequestState.loading,
      ));
      final result = await useCase(AgencyHistoryParam(
          month: event.month,
          year: event.year,
          agencyId: event.agencyId,
          page: event.page));
      result.fold((l) {
        emit(state.copyWith(
            requestState: RequestState.error,
            message: NetworkExceptions.getErrorMessage(l)));
      }, (r) {
        emit(state.copyWith(requestState:handleLoadedResponse( r.data), admins: r.data));
      });
    });


  }
}
