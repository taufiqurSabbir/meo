import 'package:general/src/features/agency/agency.dart';

import '../../../../core/index.dart';
class AgencyRequestInfoUC
    extends UseCaseWithoutParams<BaseResponse<AgencyRequestInfoModel>> {
  final AgencyBaseRepository repository;

  const AgencyRequestInfoUC({required this.repository});

  @override
  ResultFuture<BaseResponse<AgencyRequestInfoModel>> call() {
    return repository.agencyRequestInfo();
  }
}
