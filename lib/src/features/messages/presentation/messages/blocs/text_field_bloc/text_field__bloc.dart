import 'dart:async';
import 'dart:io';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/messages/messages.dart';
import 'package:uuid/uuid.dart';

part 'text_field__event.dart';
part 'text_field_state.dart';

class TextFieldBloc extends Bloc<TextFieldEvents, TextFieldStates> {
  TextFieldBloc()
      : super(
          TextFieldStates(
            recordController: RecorderController(),
          ),
        ) {
    on<ChangeStateRecord>(_changeState);
  }

  Future<void> _changeState(
    ChangeStateRecord event,
    Emitter<TextFieldStates> emit,
  ) async {}

  Future<void> toggleRecorder() async {
    switch (state.isRecording) {
      case true:
        stopRecord();
        break;
      case false:
        startRecord();
        break;
    }
  }

  Future<void> startRecord() async {
    try {
      await _openTheRecorder();
      startTimerCountDown();
      final String uniqueKey = const Uuid().v4() +
          DateTime.now().toIso8601String().replaceAll('.', '-');
      Directory tempDir = await getTemporaryDirectory();
      String tempPath = tempDir.path;
      emit(state.copyWith(voice: File("$tempPath/$uniqueKey.mp3")));
      await state.recordController.record(path: state.voice?.path);
      emit(state.copyWith(isRecording: true));
      di<ToggleAppBarBloc>().add(const InitAppBarEvent());
    } catch (error) {
      if (state.timer?.isActive == true) state.timer?.cancel();
      emit(state.copyWith(isRecording: false, isVoiceNull: true));
    }
  }

  Future<void> _openTheRecorder() async {
    PermissionStatus status = await Permission.microphone.request();
    if (status != PermissionStatus.granted &&
        await state.recordController.checkPermission()) {
      throw 'Microphone permission not granted';
    }
    // final bool hasPermission = await state.value.recordCtrl.checkPermission();
    // if (hasPermission) {
    //   log("has permission");
    // } else {
    //   throw 'Microphone permission not granted';
    // }
  }

  Future<void> stopRecord() async {
    await state.recordController.stop();
    if (state.timer?.isActive == true) state.timer?.cancel();
    emit(
      state.copyWith(
        isRecording: false,
         isPaused: false,
        isDisplayVoice: false,
        isVoiceNull: true,
      ),
    );
  }

  Future<void> removeRecorder() async {
    await state.recordController.stop();
    emit(
      state.copyWith(
        isRecording: false,
         isPaused: false,
        isDisplayVoice: false,
        isVoiceNull: true,
      ),
    );
  }

  void startTimerCountDown() async {
    state.timer?.cancel();
    await state.recordController.stop();
    emit(state.copyWith(counter: 0));
    const second = Duration(seconds: 1);
    emit(
      state.copyWith(
        timer: Timer.periodic(
          second,
          (Timer timer) {
            emit(state.copyWith(counter: state.counter + 1));
          },
        ),
      ),
    );
  }

  Future<void> pauseOrResumeRecorder() async {
  if (state.isPaused) {
    await state.recordController.record(path: state.voice?.path, );
    
    const second = Duration(seconds: 1);
    emit(
      state.copyWith(
        timer: Timer.periodic(
          second,
          (Timer timer) {
            emit(state.copyWith(counter: state.counter + 1));
          },
        ),
        isPaused: false,
      ),
    );
  } else {
    await state.recordController.pause();
    state.timer?.cancel(); 
    emit(state.copyWith(isPaused: true));
  }
}


}
