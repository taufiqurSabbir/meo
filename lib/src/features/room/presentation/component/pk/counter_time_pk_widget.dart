import 'dart:async';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/component/pk/pk_functions.dart';
import 'package:general/src/features/room/presentation/component/pk/pk_widget.dart';
import 'package:general/src/features/room/presentation/manager/manager_pk/pk_bloc.dart';
import 'package:general/src/features/room/presentation/manager/manager_pk/pk_events.dart';

class CounterPkTimeWidget extends StatelessWidget {
  final String ownerId;
  final String roomId;
  final String? initMunite;
  final String? initSecond;
  const CounterPkTimeWidget({
    this.initMunite,
    this.initSecond,
    required this.ownerId,
    required this.roomId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      "${PkController.timeMinutePK} : ${PkController.timeSecondPK}",
      style: context.bodyMedium.size(15).w300.colorExt(
            ColorManager.whiteColor,
          ),
    );
  }
}

class SetTimerPK {
  final StreamController<TimeData> streamController =
      StreamController<TimeData>.broadcast();

  Timer? _timer;

  // Getters
  Stream<TimeData> get stream => streamController.stream;
  Timer? get timer => _timer;

  void start(BuildContext context, String ownerId, String roomId) {
    di<SetTimerPK>().timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateSeconds(context, ownerId, roomId);
    });
  }

  void _updateSeconds(BuildContext context, String ownerId, String roomId) {
    if (PkController.timeMinutePK < 1 && PkController.timeSecondPK < 1) {
      // Time is up
      if (MyDataModel.getInstance().id.toString() == ownerId) {
        di<PKBloc>().add(ClosePKEvent(roomId: roomId, pkId: PKWidget.pkId));
        di<SetTimerPK>().timer?.cancel();
      }
    } else if (PkController.timeSecondPK < 1) {
      PkController.timeSecondPK = 59;
      PkController.timeMinutePK--;
      di<TimeData>().setMinute = PkController.timeMinutePK;
      di<TimeData>().setSecond = PkController.timeSecondPK;
      streamController.sink.add(di<TimeData>());
    } else {
      PkController.timeSecondPK--;
      di<TimeData>().setSecond = PkController.timeSecondPK;
      streamController.sink.add(di<TimeData>());
    }
  }
}

class TimeData {
  int minute;
  int second;

  TimeData({this.minute = 0, this.second = 0});

  int get getMinute => minute;

  set setMinute(int minute) => this.minute = minute;

  int get getSecond => second;

  set setSecond(int second) => this.second = second;
}
