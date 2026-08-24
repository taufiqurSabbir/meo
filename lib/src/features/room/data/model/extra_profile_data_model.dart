import 'package:general/src/features/auth/data/model/family_model.dart';
import 'package:general/src/features/cp/cp.dart';

import '../../../../core/utils/methods.dart';
import '../../../profile/data/model/gift_history_model.dart';
import '../../domain/entities/extra_profile_data_entity.dart';

class ExtraProfileDataModel extends ExtraProfileDataEntity {
  ExtraProfileDataModel(
      {super.familyData,
      super.achievementImages,
      super.gifts,
      super.cp,
      super.isFollow});

  factory ExtraProfileDataModel.fromJson(Map<String, dynamic> json) {
    return ExtraProfileDataModel(
      familyData: json['family_data'] != null
          ? FamilyModel.fromJson(json['family_data'])
          : null,
      isFollow: parseValue<bool>(json['is_followed'], false),
      achievementImages:
          parseValue<List<String>>(json['achievement_images'], []),
      gifts: json['gifts'] != null
          ? List<GiftHistoryModel>.from(
              json['gifts'].map((x) => GiftHistoryModel.fromJson(x)))
          : null,
      cp: json['cp'] != null
          ? MainCp.fromJson(parseValue<Map<String, dynamic>>(json['cp'], {}))
          : null,
    );
  }
}
