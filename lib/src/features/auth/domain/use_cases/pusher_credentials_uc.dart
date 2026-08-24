
import '../../../../../reels_viewer/reels_viewer.dart';
import '../../auth.dart';
import '../../data/model/pusher_credential_model.dart';

class PusherCredentialsUc extends UseCaseWithoutParams<BaseResponse<PusherCredentialModel>> {
  final BaseAuthenticationRepository _repo;

  const PusherCredentialsUc(this._repo);

  @override
  ResultFuture<BaseResponse<PusherCredentialModel>> call() async {
    return await _repo.getPusherCredentials();
  }
}