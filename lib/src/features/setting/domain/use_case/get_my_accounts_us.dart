import 'package:general/src/core/base/base_repository.dart';
import 'package:general/src/core/base/base_use_case.dart';
import 'package:general/src/features/setting/data/model/my_accounts_model.dart';

import 'package:general/src/core/base/base_response.dart';
import 'package:general/src/features/setting/domain/base_repo/settings_base_repository.dart';

class GetMyAccountsUseCase extends UseCaseWithoutParams<BaseResponse<MyAccountsModel>> {
  final SettingsBaseRepository repository;

  const GetMyAccountsUseCase({required this.repository});

  @override
  ResultFuture<BaseResponse<MyAccountsModel>> call() {
    return repository.getMyAccounts();
  }
}