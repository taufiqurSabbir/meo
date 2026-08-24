import 'package:general/src/features/room/data/model/agora_tokens_model.dart';
import 'package:general/src/features/room/room.dart';
import '../../../../core/index.dart';

class GetAgoraTokenUC extends UseCaseWithParams<BaseResponse<AgoraTokensModel>, String> {
  final RoomBaseRepository _repo;

  GetAgoraTokenUC(this._repo);

  @override
  ResultFuture<BaseResponse<AgoraTokensModel>> call(String params) async {
    final result = await _repo.getAgoraToken(params);
    return result;
  }
}
