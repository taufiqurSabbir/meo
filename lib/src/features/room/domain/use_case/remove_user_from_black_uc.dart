import 'package:general/src/features/room/domain/base_repository/room_base_repository.dart';
import 'package:general/src/core/index.dart';

class RemoveUserFromBlackUc extends UseCaseWithParams<String,RemoveAdminParameter>{

  final RoomBaseRepository _repo;

  RemoveUserFromBlackUc(this._repo);

  @override
  ResultFuture<String> call(RemoveAdminParameter params) async {
    return await _repo.removeUserFromBlockList(params);
  }
}