import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';

class LuckyGiftController {
  LuckyGiftController._internal();

  static final LuckyGiftController _instance = LuckyGiftController._internal();

  static LuckyGiftController get instance => _instance;

  List<LuckyGiftModel> tempLuckyGiftData = [];
  int numOfRequest = 0;

  static const String showLuckyGiftAnimation = 'showLuckyGiftAnimation';
  static const String endLuckyGiftforReciver = 'endLuckyGiftforReciver';

  SeatPosition? getSeatPosition(String userId) {
    final context = RoomScreenState.seatAvatarKeys[userId]?.currentContext;
    if (context != null) {
      final box = context.findRenderObject() as RenderBox;
      final offset = box.localToGlobal(Offset.zero);

      final adjustedX = offset.dx;
      final adjustedY = offset.dy -
          (ConstantsManager.isTempoApp == true
              ? AppBar().preferredSize.height.toInt()
              : 0);

      return SeatPosition(x: adjustedX, y: adjustedY);
    }
    return null;
  }

  void dispose() {
    tempLuckyGiftData.clear();
    numOfRequest = 0;
  }
}

class SeatPosition {
  double x;
  double y;
  SeatPosition({required this.x, required this.y});
}
