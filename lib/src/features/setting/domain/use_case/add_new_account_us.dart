import 'package:general/src/core/base/base_repository.dart';
import 'package:general/src/core/base/base_use_case.dart';
import 'package:general/src/features/setting/domain/base_repo/settings_base_repository.dart';
import '../../../../core/base/base_response.dart';

class AddNewAccountUseCase  extends UseCaseWithParams<BaseResponse<String>,String> {
  final SettingsBaseRepository baseRepository;
  AddNewAccountUseCase({required this.baseRepository});

  @override
  ResultFuture<BaseResponse<String>> call(String params) {
    final result =  baseRepository.addNewAccount(newToken: params);
    return result;
  }
}
