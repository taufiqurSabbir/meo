import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/manager/emojie_manager/emojie_event.dart';
import 'package:general/src/features/room/presentation/manager/emojie_manager/emojie_state.dart';
import 'package:general/src/features/room/room.dart';

class EmojieBloc extends Bloc<EmojieEvents, EmojieStates> {
  final EmojiUC emojieUseCase;

  EmojieBloc({required this.emojieUseCase})
      : super(const EmojieInitialState()) {
    on<GetEmojieEvent>(((event, emit) async {
      emit(GetEmojieLoadingState());
      final result = await emojieUseCase.call();

      result.fold(
        (l) => emit(GetEmojieErrorState(
            message: NetworkExceptions.getErrorMessage(l))),
        (r) {
          // for (int i = 0; i < r.data!.length; i++) {
          //   HiveManager.instance.saveData<String>(
          //       KeysManager.emojiCacheKey, r.data![i].id.toString(), r.data![i].emoji);
          // }
          emit(GetEmojieSucssesState(data: r.data!));
        },
      );
    }));
  }
}
