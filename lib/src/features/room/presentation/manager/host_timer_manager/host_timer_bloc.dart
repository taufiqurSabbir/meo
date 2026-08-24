import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'host_timer_event.dart';
part 'host_timer_state.dart';

class HostTimerBloc extends Bloc<HostTimerEvent, HostTimerState> {
  Timer? _timer;

  HostTimerBloc() : super(HostTimerState.initial()) {
    on<StartHostTimer>(_onStart);
    on<StopHostTimer>(_onStop);
    on<TickHostTimer>(_onTick);
  }

  void _onStart(StartHostTimer event, Emitter<HostTimerState> emit) {
    _timer?.cancel();
    emit(state.copyWith(elapsedSeconds: 0, isRunning: true));

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(TickHostTimer());
    });
  }

  void _onStop(StopHostTimer event, Emitter<HostTimerState> emit) {
    _timer?.cancel();
    emit(state.copyWith(isRunning: false));
  }

  void _onTick(TickHostTimer event, Emitter<HostTimerState> emit) {
    emit(state.copyWith(elapsedSeconds: state.elapsedSeconds + 1));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
