import 'package:general/src/features/auth/data/model/charge_level_model.dart';
import 'package:general/src/features/auth/domain/entities/user_levels_entity.dart';

import '../../auth.dart';

class UserLevelsModel extends UserLevelsEntity {
  const UserLevelsModel({
    super.level,
    super.chargeLevel,
  });

  factory UserLevelsModel.fromJson(Map<String, dynamic> json) =>
      UserLevelsModel(
        chargeLevel: json["gift_level"] == null
            ? null
            : ChargeLevelModel.fromJson(json["charge_level"]),
        level: json["gift_level"] == null
            ? null
            : LevelModel.fromJson(json["gift_level"]),
      );
}
