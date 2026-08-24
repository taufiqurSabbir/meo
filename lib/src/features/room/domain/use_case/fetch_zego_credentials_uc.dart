import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';

class FetchZegoCredentialsUc {
  final RoomBaseRepository _repo;

  FetchZegoCredentialsUc(this._repo);

  @override
  // ignore: override_on_non_overriding_member
  ResultFuture<BaseResponse<String>> call() async {
    final result = await _repo.fetchZegoCredentials();
    return result;
  }
}
