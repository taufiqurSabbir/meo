import 'package:general/src/features/room/domain/base_repository/room_base_repository.dart';
import 'package:general/src/core/index.dart';

class MuteMicUC extends UseCaseWithParams<String,UpMicrophoneParameter>{

  final RoomBaseRepository _repo;

  MuteMicUC(this._repo);

  @override
  ResultFuture<String> call(UpMicrophoneParameter params) async{

    return await _repo.muteMic(params);
  }
}


class UnMuteMicUC extends UseCaseWithParams<String,UpMicrophoneParameter>{

  final RoomBaseRepository _repo;

  UnMuteMicUC(this._repo);

  @override
  ResultFuture<String> call(UpMicrophoneParameter params) async{

    return await _repo.unMuteMic(params);
  }
}




