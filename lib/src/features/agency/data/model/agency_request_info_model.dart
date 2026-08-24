import 'package:general/src/features/agency/agency.dart';

import '../../../../../reels_viewer/reels_viewer.dart';

class AgencyRequestInfoModel extends AgencyRequestInfoEntity {
  const AgencyRequestInfoModel({
    required super.canMakeRequest,
    required super.canCancelRequest,
  });

  factory AgencyRequestInfoModel.fromJson(Map<String, dynamic> json) {
    return AgencyRequestInfoModel(
      canMakeRequest: parseValue<bool>( json["can_make_request"], false) ,
      canCancelRequest: parseValue<bool>(json["can_cancel_request"], false) ,
    );
  }
}
