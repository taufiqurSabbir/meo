import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';

class VerifyCodeUC
    extends UseCaseWithParams<BaseResponse<String>, AuthParameterUC> {
  final BaseAuthenticationRepository _repo;

  const VerifyCodeUC(this._repo);

  @override
  ResultFuture<BaseResponse<String>> call(params) async {
    return await _repo.verifyCode(params: params);
  }
}
