import 'package:general/src/features/reels/domain/use_case/make_like_use_case.dart';
import 'package:general/src/features/reels/presentation/main_reels_page/bloc/get_reels/get_reels_bloc.dart';

import '../../../../../../core/index.dart';

part 'make_like_event.dart';
part 'make_like_state.dart';

class MakeLikeBloc extends Bloc<BaseMakeLikeEvent, MakeLikeState> {
  final MakeLikeUseCase makeLikeUseCase;

  MakeLikeBloc(this.makeLikeUseCase) : super(const MakeLikeState()) {
    on<MakeLikeEvent>((event, emit) async {
      di<GetReelsBloc>()
          .add(LocalMakeLikeEvent(ReelParam(reelId: event.reelId)));
      emit(state.copyWith(requestState: RequestState.loading));

      final result = await makeLikeUseCase(event.reelId);
      result.fold(
            (failure) => emit(
          state.copyWith(
            requestState: RequestState.error,
            errorMessage: NetworkExceptions.getErrorMessage(failure),
          ),
        ),
        (success) {
          emit(
            state.copyWith(
              requestState: RequestState.loaded,
              successMessage: success.message,
            ),
          );


        },
      );
    });
  }
}
