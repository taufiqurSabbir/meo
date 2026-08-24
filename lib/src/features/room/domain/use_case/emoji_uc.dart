import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/room.dart';

class EmojiUC extends UseCaseWithoutParams<BaseResponse<List<EmojiModel>>> {
  final RoomBaseRepository _repo;
  EmojiUC(this._repo);

  @override
  ResultFuture<BaseResponse<List<EmojiModel>>> call() async {
    return await _repo.fetchEmoji();
  }
}
