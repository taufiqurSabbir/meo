import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/domain/base_repository/room_base_repository.dart';

class SendGiftUC extends UseCaseWithParams<String, GiftParameter> {
  final RoomBaseRepository _repo;

  SendGiftUC(this._repo);

  @override
  ResultFuture<String> call(GiftParameter params) async {
    final result = await _repo.sendGifts(params);
    return result;
  }
}
