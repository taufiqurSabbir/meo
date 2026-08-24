import 'package:general/src/core/index.dart';
import 'package:general/src/features/room/domain/base_repository/room_base_repository.dart';

class UpMicUC  extends UseCaseWithParams<String,UpMicrophoneParameter>{

  final RoomBaseRepository _repo;


  UpMicUC( this._repo);

  @override
  ResultFuture<String> call(UpMicrophoneParameter params) async {
   final result = await _repo.upMic(params);
   return result ;
  }


}