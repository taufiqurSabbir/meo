import 'package:general/src/features/room/domain/base_repository/room_base_repository.dart';
import 'package:general/src/core/index.dart';

class AddAdminUC extends UseCaseWithParams<String,AddAdminParameter>{

  final RoomBaseRepository _repo;

  AddAdminUC(this._repo);

  @override
  ResultFuture<String> call(AddAdminParameter params) async {
    return await _repo.addAdmin(params) ;
  }
}