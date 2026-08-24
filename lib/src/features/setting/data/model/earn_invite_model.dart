import 'package:general/src/features/setting/domain/entities/earn_invite_entity.dart';

class EarnInviteModel extends EarnInviteEntity {
  const EarnInviteModel({
    required super.totalEarned,
    required super.dayEarned,
    required super.totalInvited,
    required super.dayInvited,
  });
  factory EarnInviteModel.fromMap(Map<String, dynamic> map) {
    int parseValue(dynamic value) => value != null ? int.tryParse(value.toString()) ?? 0 : 0;

    return EarnInviteModel(
      totalEarned: parseValue(map['totalEarned']),
      dayEarned: parseValue(map['earnedDay']),
      totalInvited: parseValue(map['TotalInvited']),
      dayInvited: parseValue(map['invitedDay']),
    );
  }

}
