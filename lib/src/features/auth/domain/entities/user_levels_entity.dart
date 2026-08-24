import 'package:equatable/equatable.dart';
import 'package:general/src/features/auth/auth.dart';
import 'package:general/src/features/auth/domain/entities/charge_level_entity.dart';


class UserLevelsEntity extends Equatable {
  final LevelEntity? level;
  final ChargeLevelEntity? chargeLevel;

  const UserLevelsEntity({
    this.chargeLevel,
    this.level,
  });

  @override
  List<Object?> get props => [level, chargeLevel];
}

