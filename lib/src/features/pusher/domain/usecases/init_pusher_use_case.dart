import 'package:general/src/core/index.dart';
import 'package:general/src/features/pusher/domain/repository/base_pusher_repository.dart';

import '../../../auth/data/model/pusher_credential_model.dart';

class InitPusherUseCase extends UseCaseWithParams<void,PusherCredentialModel> {
  final BasePusherRepository repo;
  const InitPusherUseCase(this.repo);

  @override
  ResultVoid call(PusherCredentialModel params) async => await repo.initPusher(params);
}
