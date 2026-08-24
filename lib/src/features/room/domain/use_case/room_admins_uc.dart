import 'package:general/src/features/auth/data/model/user_model.dart';
import 'package:general/src/features/room/domain/base_repository/room_base_repository.dart';
import 'package:general/src/core/index.dart';

class RoomAdminsUC extends UseCaseWithParams<List<UserModel>, GetAdminParameter>{
     final RoomBaseRepository _repo;

     RoomAdminsUC(this._repo);

   @override
   ResultFuture<List<UserModel>> call(GetAdminParameter param) async {
     return await _repo.roomAdmins(ownerId: param.ownerId, roomId: param.roomId);
   }

}