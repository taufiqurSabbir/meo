import 'package:equatable/equatable.dart';

class CharismaEntity extends Equatable {
  final int userId;
  final double total;
  final int position;

  const CharismaEntity({
    required this.userId,
    required this.total,
    required this.position,
  });

  @override
  List<Object?> get props => [userId, total, position];
}


class CharismaExtraDataEntity extends Equatable {
  final List<CharismaEntity>? charisma;

  const CharismaExtraDataEntity({required this.charisma});

  @override
  List<Object?> get props => [charisma];
}

