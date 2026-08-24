import 'package:general/src/features/room/domain/base_repository/room_base_repository.dart';
import 'package:general/src/core/index.dart';

class LeaveMicUC extends UseCaseWithParams<String,UpMicrophoneParameter>{
  final RoomBaseRepository _repo;


  LeaveMicUC(this._repo);

  @override
  ResultFuture<String> call(UpMicrophoneParameter params)async {
    return await _repo.leaveMic(params);
  }


}