import 'package:equatable/equatable.dart';

abstract class FetchZegoCredentialsState extends Equatable {
  const FetchZegoCredentialsState();

  @override
  List<Object> get props => [];
}

class FetchZegoCredentialsInitial extends FetchZegoCredentialsState {}

class FetchZegoCredentialsLoading extends FetchZegoCredentialsState {}

class FetchZegoCredentialsSucsses extends FetchZegoCredentialsState {
  final String data;
  const FetchZegoCredentialsSucsses({required this.data});
}

class FetchZegoCredentialsError extends FetchZegoCredentialsState {
  final String error;
  const FetchZegoCredentialsError({required this.error});
}
