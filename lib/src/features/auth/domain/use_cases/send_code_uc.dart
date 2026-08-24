import 'package:general/src/core/index.dart';
import 'package:general/src/features/auth/auth.dart';

class SendCodeUc
    extends UseCaseWithParams<BaseResponse<String>, String> {
  final BaseAuthenticationRepository _repo;

  const SendCodeUc(this._repo);

  @override
  ResultFuture<BaseResponse<String>> call(params) async {
    return await _repo.sendCode(phone: params);
  }
}
