import 'package:general/src/features/agency/agency.dart';

import '../../../../core/index.dart';
class CreateAgencyUC
    extends UseCaseWithParams<BaseResponse<String>, CreateAgencyParameter> {
 final AgencyBaseRepository repository;

 const CreateAgencyUC({required this.repository});

  @override
  ResultFuture<BaseResponse<String>> call(params) {
    return repository.createAgency(params);
  }
}
