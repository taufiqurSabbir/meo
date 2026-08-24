import 'package:equatable/equatable.dart';

abstract class CreateAgencyStates extends Equatable {
  const CreateAgencyStates();
  @override
  List<Object?> get props => [];
}

class CreateAgencyStatesInitial extends CreateAgencyStates {
  const CreateAgencyStatesInitial();
}

class CreateAgencyStatesLoading extends CreateAgencyStates {
  const CreateAgencyStatesLoading();
}

class CreateAgencyStatesSuccess extends CreateAgencyStates {
  final String message;
  const CreateAgencyStatesSuccess({required this.message});
}

class CreateAgencyStatesError extends CreateAgencyStates {
  final String message;
  const CreateAgencyStatesError({required this.message});
  @override
  List<Object?> get props => [message];
}
