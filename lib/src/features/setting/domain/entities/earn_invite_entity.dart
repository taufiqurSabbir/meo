import 'package:equatable/equatable.dart';

class EarnInviteEntity extends Equatable {
  final int totalEarned;
  final int dayEarned;
  final int totalInvited;
  final int dayInvited;

  const EarnInviteEntity({
    required this.totalEarned,
    required this.dayEarned,
    required this.totalInvited,
    required this.dayInvited,
  });

  @override
  List<Object> get props => [totalEarned, dayEarned, totalInvited, dayInvited,];
}
