import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';

class ChangeRoomModeUC extends UseCaseWithParams<String,ChangeRoomModeParameter>{
  final RoomBaseRepository _repo;
  ChangeRoomModeUC(this._repo);

  @override
  ResultFuture<String> call(ChangeRoomModeParameter params) async {
    return await _repo.roomMode(params);
  }
}
