part of 'cp_profile_bloc.dart';

abstract class CpProfileEvents extends Equatable {
  const CpProfileEvents();
}

class GetCpProfileEvents extends CpProfileEvents {
  final String userId;

  const GetCpProfileEvents({required this.userId});

  @override
  List<Object?> get props => [
        userId,
      ];
}

class BuyCpSeatsEvents extends CpProfileEvents {
  final String wareId;

  const BuyCpSeatsEvents({required this.wareId});

  @override
  List<Object?> get props => [
        wareId,
      ];
}
