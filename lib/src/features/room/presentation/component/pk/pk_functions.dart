import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/presentation/component/pk/counter_time_pk_widget.dart';
import 'package:general/src/features/room/presentation/component/pk/pk_widget.dart';
import 'package:general/src/features/room/presentation/room_controller.dart';
import 'package:svgaplayer_plus/svgaplayer_flutter.dart';

class PkController {
  static const String showPk = "showPK";
  static const String hidePk = "hidePK";
  static const String startPk = "startPK";
  static const String updatePk = "updatePk";
  static const String closePk = "closePk";
  static int timeSecondPK = 0;
  static int scoreTeam1 = 0;
  static int scoreTeam2 = 0;
  static double precantgeTeam1 = 0.5;
  static double precantgeTeam2 = 0.5;
  static double scoreBlue = 0.5;
  static double scoreRed = 0.5;
  static bool winRedTeam = false;
  static bool winBlueTeam = false;
  static int timeMinutePK = 0;
  static late SVGAAnimationController animationControllerRedTeam;
  static late SVGAAnimationController animationControllerBlueTeam;
  static List<int> teamRed = [1, 2, 5, 6];
  static List<int> teamBlue = [3, 4, 7, 8];

  static ValueNotifier<bool> isPK = ValueNotifier<bool>(false);
  static ValueNotifier<bool> showPK = ValueNotifier<bool>(false);
  static ValueNotifier<int> updatePKNotifier = ValueNotifier<int>(0);
}

void activePK() {
  PkController.isPK.value
      ? PkController.isPK.value = false
      : PkController.isPK.value = true;
}

void showPK(TickerProvider ticker) {
  PkController.animationControllerRedTeam =
      SVGAAnimationController(vsync: ticker);
  PkController.animationControllerBlueTeam =
      SVGAAnimationController(vsync: ticker);
  PkController.showPK.value = true;
  PkController.isPK.value = true;
}

void startPK(
    Map<String, dynamic> result, String ownerId, String roomId, BuildContext context) {
  PkController.timeMinutePK = int.parse(result[messageContent]["PkTime"]);
  PkController.timeSecondPK = 0;
  PkController.scoreTeam2 = 0;
  PkController.precantgeTeam1 = 0.5;
  PkController.precantgeTeam2 = 0.5;
  PKWidget.isStartPK.value = true;
  PkController.showPK.value = true;
  PkController.isPK.value = true;
  PkController.scoreTeam1 = 0;
  PkController.updatePKNotifier.value = PkController.updatePKNotifier.value + 1;

  di<SetTimerPK>().start(context, ownerId, roomId);
}

void hidePK() {
  PkController.showPK.value = false;
  restorePKData();
  PkController.isPK.value = false;
  PKWidget.isStartPK.value = false;
  PkController.timeSecondPK = 0;
  if (di<SetTimerPK>().timer != null) {
    di<SetTimerPK>().timer!.cancel();
  }
  PkController.animationControllerBlueTeam.dispose();
  PkController.animationControllerRedTeam.dispose();
}

void updatePK(Map<String, dynamic> result) {
  PkController.scoreTeam2 = result[messageContent]['scoreTeam2'];
  PkController.precantgeTeam1 =
      double.parse(result[messageContent]['percentagepk_team1']);
  PkController.precantgeTeam2 =
      double.parse(result[messageContent]['percentagepk_team2']);
  PkController.scoreTeam1 = result[messageContent]['scoreTeam1'];
  PkController.updatePKNotifier.value = PkController.updatePKNotifier.value + 1;
}

void closePKKey(Map<String, dynamic> result) {
  PkController.scoreTeam2 = result[messageContent]['scoreTeam2'];
  PkController.precantgeTeam1 =
      double.parse(result[messageContent]['percentagepk_team1']);
  PkController.precantgeTeam2 =
      double.parse(result[messageContent]['percentagepk_team2']);
  PKWidget.isStartPK.value = false;
  PkController.scoreTeam1 = result[messageContent]['scoreTeam1'];
  PkController.updatePKNotifier.value = PkController.updatePKNotifier.value + 1;
  if (result[messageContent]['winner_Team'] == 2) {
    loadAnimationBlueTeam("images/WIN.svga");
    loadAnimationRedTeam("images/LOSE.svga");
  } else if (result[messageContent]['winner_Team'] == 1) {
    loadAnimationBlueTeam("images/LOSE.svga");
    loadAnimationRedTeam("images/WIN.svga");
  } else {
    loadAnimationBlueTeam("files/ce611dcb83b465805d552565d0705be4.svga");
    loadAnimationRedTeam("files/091e42c561800ca052493228e2165d70.svga");
  }
  PkController.timeSecondPK = 0;
  if (di<SetTimerPK>().timer != null) {
    di<SetTimerPK>().timer!.cancel();
  }
}

Future<void> loadAnimationRedTeam(String img) async {
  final videoItem =
      await SVGAParser.shared.decodeFromURL("${EndPoints.storageURL}$img");
  PkController.animationControllerRedTeam.videoItem = videoItem;
  PkController.animationControllerRedTeam.forward().whenComplete(() {
    return PkController.animationControllerRedTeam.videoItem = null;
  });
}

Future<void> loadAnimationBlueTeam(String img) async {
  final videoItem =
      await SVGAParser.shared.decodeFromURL("${EndPoints.storageURL}$img");
  PkController.animationControllerBlueTeam.videoItem = videoItem;
  PkController.animationControllerBlueTeam.forward().whenComplete(() {
    return PkController.animationControllerBlueTeam.videoItem = null;
  });
}

void restorePKData() {
  PkController.scoreTeam2 = 0;
  PkController.precantgeTeam1 = 0.5;
  PkController.precantgeTeam2 = 0.5;
  PkController.scoreTeam1 = 0;
}
