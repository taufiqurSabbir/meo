import 'package:equatable/equatable.dart';

abstract class EmojieEvents extends Equatable {
  const EmojieEvents();
}

class GetEmojieEvent extends EmojieEvents {
  @override
  List<Object?> get props => [];
}
