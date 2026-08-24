import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/domain/base_repository/room_base_repository.dart';

class ExitRoomUC extends UseCaseWithParams<Unit,String>{
  final RoomBaseRepository _repo;

  ExitRoomUC( this._repo);

  @override
  ResultFuture<Unit> call(String params) async {
    final result = await _repo.exitRoom(params);
    return result;
  }
}
