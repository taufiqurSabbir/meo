import 'package:general/src/features/agency/agency.dart';

import '../../../../core/index.dart';
class AgencySearchUC
    extends UseCaseWithParams<BaseResponse<AgencySearchModel>,String> {
  final AgencyBaseRepository repository;

  const AgencySearchUC({required this.repository});

  @override
  ResultFuture<BaseResponse<AgencySearchModel>> call(params) {
    return repository.agencySearch( id: params);
  }
}

