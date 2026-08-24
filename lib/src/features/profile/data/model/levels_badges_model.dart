
import '../../../../core/utils/methods.dart';
import '../../domain/entities/level_badges_entity.dart';

class LevelsBadgesModel extends LevelBadgesEntity {
  const LevelsBadgesModel({
    super.minlevel,
    super.maxlevel,
    super.badge,
  })  ;

  factory LevelsBadgesModel.fromJson(Map<String, dynamic> json) {
    return LevelsBadgesModel(
      minlevel: parseValue<int>(json['minlevel'], 0),
      maxlevel: parseValue<int>(json['maxlevel'], 0),
      badge: parseValue<String>(json['badge'], ''),
    );
  }

}


class BadgesModel extends BadgesEntity {
  const BadgesModel({
    super.reciver,
    super.sender,
    super.charge,
  })  ;

  factory BadgesModel.fromJson(Map<String, dynamic> json) {
    return BadgesModel(
      sender: json['sender'] != null
          ? (json['sender'] as List)
          .map((e) => LevelsBadgesModel.fromJson(e))
          .toList() :[],
      reciver: json['receiver'] != null
          ? (json['receiver'] as List)
          .map((e) => LevelsBadgesModel.fromJson(e))
          .toList() :[],
      charge: json['charge'] != null
          ? (json['charge'] as List)
          .map((e) => LevelsBadgesModel.fromJson(e))
          .toList() :[],

    );
  }


}
