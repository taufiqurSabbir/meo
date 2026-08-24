import 'package:general/src/core/index.dart';

import '../../../../domain/use_case/create_agency_use_case.dart';
import 'create_agency_event.dart';
import 'create_agency_state.dart';

class CreateAgencyBloc extends Bloc<BaseCreateAgencyEvent, CreateAgencyStates> {
  final CreateAgencyUC createAgencyUseCase;

  CreateAgencyBloc({required this.createAgencyUseCase})
      : super(const CreateAgencyStatesInitial()) {
    on<CreateAgencyEvent>(_createAgencyEvent);
  }

  Future<void> _createAgencyEvent(
    CreateAgencyEvent event,
    Emitter<CreateAgencyStates> emit,
  ) async {
    emit(const CreateAgencyStatesLoading());
    final result = await createAgencyUseCase.call(
      CreateAgencyParameter(
        frontIdCard: event.frontIdCard,
        backIdCard: event.backIdCard,
        video: event.video,
        phone: event.phone,
        email: event.email,
        country: event.country,
        userId: event.userId,
        apps: event.apps,
        count: event.count,
        username: event.username,
        salary: event.salary,
      ),
    );

    result.fold(
      (l) => emit(CreateAgencyStatesError(
        message: NetworkExceptions.getErrorMessage(l),
      )),
      (r) => emit(CreateAgencyStatesSuccess(message: r.message)),
    );
  }
}
