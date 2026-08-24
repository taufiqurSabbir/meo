import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/domain/use_case/fetch_zego_credentials_uc.dart';
import 'package:general/src/features/room/presentation/manager/fetch_zego_credentials_bloc/fetch_zego_credentials_event.dart';
import 'package:general/src/features/room/presentation/manager/fetch_zego_credentials_bloc/fetch_zego_credentials_state.dart';

class FetchZegoCredentialsBloc
    extends Bloc<BaseFetchZegoCredentialsEvent, FetchZegoCredentialsState> {
  FetchZegoCredentialsUc fetchZegoCredentialsUc;
  FetchZegoCredentialsBloc({required this.fetchZegoCredentialsUc})
      : super(FetchZegoCredentialsInitial()) {
    on<FetchZegoCredentialsEvent>((event, emit) async {
      emit(FetchZegoCredentialsLoading());
      final result = await fetchZegoCredentialsUc.call();

      result.fold(
        (l) => emit(FetchZegoCredentialsError(
            error: NetworkExceptions.getErrorMessage(l))),
        (r) => emit(FetchZegoCredentialsSucsses(data: r.data!)),
      );
    });
  }
}
