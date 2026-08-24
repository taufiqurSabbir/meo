import 'package:equatable/equatable.dart';
import 'package:general/src/features/auth/data/model/family_model.dart';
import 'package:general/src/features/profile/data/model/gift_history_model.dart';

import '../../../cp/cp.dart';

class ExtraProfileDataEntity extends Equatable {
  FamilyModel? familyData;
  List<String>? achievementImages;
  List<GiftHistoryModel>? gifts;
  MainCp? cp;
  bool? isFollow;

  ExtraProfileDataEntity(
      {this.familyData,
      this.achievementImages,
      this.gifts,
      this.cp,
      this.isFollow});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [familyData, achievementImages, gifts, cp, isFollow];
}
