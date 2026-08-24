import 'package:general/src/features/room/domain/base_repository/room_base_repository.dart';
import 'package:general/src/core/index.dart';


class LockMicUC extends UseCaseWithParams<String,UpMicrophoneParameter>{

  final RoomBaseRepository _repo;
  LockMicUC( this._repo);


  @override
  ResultFuture<String> call(UpMicrophoneParameter params) async{

    return await _repo.lockMic(params);
  }

}

class UnLockMicUC extends UseCaseWithParams<String,UpMicrophoneParameter>{

  final RoomBaseRepository _repo;
  UnLockMicUC( this._repo);


  @override
  ResultFuture<String> call(UpMicrophoneParameter params) async{

    return await _repo.unLockMic(params);
  }

}

