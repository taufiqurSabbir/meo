import 'package:general/src/core/base/base_repository.dart';
import 'package:general/src/core/base/base_use_case.dart';
import 'package:general/src/features/setting/data/model/switch_account_model.dart';
import 'package:general/src/features/setting/domain/base_repo/settings_base_repository.dart';
import '../../../../core/base/base_response.dart';
import '../../../../core/base/parameters.dart';

class SwitchAccountUseCase extends UseCaseWithParams<
    BaseResponse<SwitchLoginAccountModel>, SwitchAccountParam> {
  final SettingsBaseRepository baseRepository;
  SwitchAccountUseCase({required this.baseRepository});

  @override
  ResultFuture<BaseResponse<SwitchLoginAccountModel>> call(
      SwitchAccountParam params) {
    final result = baseRepository.switchAccount(param: params);
    return result;
  }
}
