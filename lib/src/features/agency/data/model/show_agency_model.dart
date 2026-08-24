import 'package:general/src/features/agency/agency.dart';
import 'package:general/src/features/agency/data/model/information_agency_model.dart';
import 'package:general/src/features/auth/data/model/user_model.dart';

import '../../../../../reels_viewer/reels_viewer.dart';

class ShowAgencyModel extends ShowAgencyEntity {
  const ShowAgencyModel({
    super.id,
    super.name,
    super.notice,
    super.image,
    super.numOfHosts,
    super.owner,
    super.userAgencyStatus,
    super.members,
    super.agencyType,
    super.stars,
    super.admins,
  });

  factory ShowAgencyModel.fromJson(Map<String, dynamic> json) {
    return ShowAgencyModel(
      id: parseValue<int>(json['id'],0) ,
      image:parseValue<String>(json['img'],"tic_logo.jpg"),
      name:parseValue<String>(json['name'],'')  ,
      notice:  parseValue<String>(json['notice'],'') ,
      agencyType: parseValue<String>(json['agency_type'],"shipping")  ,
      numOfHosts: parseValue<int>(json['num_of_hosts'],0) ,
      userAgencyStatus: parseValue<int>(json['user_agency_status'],0),
      owner: json["owner"] != null ? UserModel.fromJson(json["owner"]) : null,
      members: json['members'] != null
          ? List<MemberModel>.from(
              json['members'].map((v) => MemberModel.fromJson(v)))
          : null,
      stars: json['star'] != null
          ? List<StarModel>.from(
              json['star'].map((v) => StarModel.fromJson(v)))
          : null,
      admins: json['admins'] != null
          ? List<StarModel>.from(
              json['admins'].map((v) => StarModel.fromJson(v)))
          : null,
    );
  }
}
