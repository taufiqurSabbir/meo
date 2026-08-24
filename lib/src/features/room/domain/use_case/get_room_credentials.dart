import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/data/model/room_credintials_model.dart';
import 'package:general/src/features/room/room.dart';

class GetRoomCredentialsUC
    extends UseCaseWithoutParams<BaseResponse<AppConfigModel>> {
  final RoomBaseRepository _repo;

  GetRoomCredentialsUC(this._repo);

  @override
  ResultFuture<BaseResponse<AppConfigModel>> call() async {
    final result = await _repo.getRoomCredentials();
    return result;
  }
}
