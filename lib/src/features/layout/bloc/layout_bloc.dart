import 'package:general/src/core/index.dart';
import 'package:general/src/features/chats/presentation/chats/view/chats_page.dart';
import 'package:general/src/features/moment/presentation/view/moment_page.dart';
import 'package:general/src/features/profile/presentation/profile/view/profile_screen.dart';


part 'layout_event.dart';
part 'layout_state.dart';

class LayoutBloc extends Bloc<LayoutEvent, LayoutState> {
  LayoutBloc() : super(const LayoutState()) {
    on<ChangeIndexEvent>(_changeIndexEvent);
  }


  void _changeIndexEvent(
    ChangeIndexEvent event,
    Emitter<LayoutState> emit,
  ) {
    emit(state.copyWith(currentIndex: event.currentIdex));
  }
}
