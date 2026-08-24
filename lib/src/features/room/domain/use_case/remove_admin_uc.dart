import 'package:general/src/features/room/domain/base_repository/room_base_repository.dart';
import 'package:general/src/core/index.dart';

class RemoveAdminUC extends UseCaseWithParams<String,RemoveAdminParameter>{

  final RoomBaseRepository _repo;

  RemoveAdminUC(this._repo);

  @override
  ResultFuture<String> call(RemoveAdminParameter params) async {
    return await _repo.removeAdmin(params);
  }
}