import 'package:general/reels_viewer/reels_viewer.dart';
import 'package:general/src/core/base/base_repository.dart';
import 'package:general/src/core/base/base_use_case.dart';
import 'package:general/src/features/home/domain/repository/base_home_repository.dart';

import '../../../../core/base/base_response.dart';
import '../../data/model/carousel_model.dart';

class GetCarouselUc
    extends UseCaseWithParams<BaseResponse<List<CarouselModel>>,CountryParams> {
  final BaseHomeRepository _repo;

  GetCarouselUc(this._repo);

  @override
  ResultFuture<BaseResponse<List<CarouselModel>>> call(CountryParams param) {
    return _repo.getCarousel(param);
  }
}
