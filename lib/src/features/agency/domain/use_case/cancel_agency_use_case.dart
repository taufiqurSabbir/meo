import 'package:general/src/features/agency/agency.dart';

import '../../../../core/index.dart';

class CancelAgencyUC extends UseCaseWithoutParams<BaseResponse<String>> {
  final AgencyBaseRepository repository;

const CancelAgencyUC({required this.repository});
  @override
  ResultFuture<BaseResponse<String>> call() {
return repository.cancelAgency();
  }
}
