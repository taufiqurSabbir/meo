import 'package:general/src/features/room/domain/entities/charisma_entity.dart';
import '../../../../core/utils/methods.dart';

class CharismaModel extends CharismaEntity {
  const CharismaModel({
    required super.userId,
    required super.total,
    required super.position,
  });

  factory CharismaModel.fromJson(Map<String, dynamic> json) {
    return CharismaModel(
      userId: parseValue<int>(json['user_id'], 0),
      total: parseValue<double>(json['total'], 0.0),
      position: parseValue<int>(json['position'], 0),
    );
  }
}

class CharismaExtraDataModel extends CharismaExtraDataEntity {
  const CharismaExtraDataModel({required super.charisma});

  factory CharismaExtraDataModel.fromJson(Map<String, dynamic> json) {
    return CharismaExtraDataModel(
      charisma: json['charisma'] != null
          ? (json['charisma'] as List)
              .map((element) =>
                  CharismaModel.fromJson(element as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  @override
  List<Object?> get props => [charisma];
}
