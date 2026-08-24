import 'package:general/src/features/room/domain/base_repository/room_base_repository.dart';
import 'package:general/src/core/index.dart';


class KickMicroPhoneUC extends UseCaseWithParams<String,KickOutParameter>{

  final RoomBaseRepository _repo;

  KickMicroPhoneUC(this._repo);

  @override
  ResultFuture<String> call(KickOutParameter params)  async{
    final result = await _repo.kickMicrophone(params) ;
    return result ;
  }
}