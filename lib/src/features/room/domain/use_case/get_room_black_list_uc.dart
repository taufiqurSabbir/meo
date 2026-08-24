import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/room/room.dart';

class GetRoomBlockListUC extends UseCaseWithParams<BaseResponse<List<UserModel>>,
    String> {
  final RoomBaseRepository _repo;

  GetRoomBlockListUC(this._repo);

  @override
  ResultFuture<BaseResponse<List<UserModel>>> call(
      String params) async {
    final result = await _repo.fetchRoomBlockList(params);
    return result;
  }
}
