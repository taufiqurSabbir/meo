import 'package:general/src/core/index.dart';

abstract class BaseFetchZegoCredentialsEvent extends Equatable {
  const BaseFetchZegoCredentialsEvent();

  @override
  List<Object> get props => [];
}

class FetchZegoCredentialsEvent extends BaseFetchZegoCredentialsEvent {}
