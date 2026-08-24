import 'package:equatable/equatable.dart';

abstract class FetchGiftEvent extends Equatable {
  const FetchGiftEvent();
  @override
  List<Object?> get props => [];
}

class FetchAppGiftEvent extends FetchGiftEvent {
  final int type;
  const FetchAppGiftEvent({required this.type});

  @override
  List<Object?> get props => [type];
}

class FetchEventGiftEvent extends FetchGiftEvent {
  final int type;
  const FetchEventGiftEvent({required this.type});

  @override
  List<Object?> get props => [type];
}

class FetchLuckyGiftEvent extends FetchGiftEvent {
  final int type;
  const FetchLuckyGiftEvent({required this.type});

  @override
  List<Object?> get props => [type];
}

class FetchSpecialGiftEvent extends FetchGiftEvent {
  final int type;
  const FetchSpecialGiftEvent({required this.type});

  @override
  List<Object?> get props => [type];
}

class FetchMomentGiftEvent extends FetchGiftEvent {
  final int type;
  const FetchMomentGiftEvent({required this.type});

  @override
  List<Object?> get props => [type];
}

class FetchFamousGiftEvent extends FetchGiftEvent {
  final int type;
  const FetchFamousGiftEvent({required this.type});

  @override
  List<Object?> get props => [type];
}

class FetchCountryGiftEvent extends FetchGiftEvent {
  final int type;
  const FetchCountryGiftEvent({required this.type});

  @override
  List<Object?> get props => [type];
}

class FetchVipGiftEvent extends FetchGiftEvent {
  final int type;
  const FetchVipGiftEvent({required this.type});

  @override
  List<Object?> get props => [type];
}
class FetchBagGiftEvent extends FetchGiftEvent {
  const FetchBagGiftEvent();

  @override
  List<Object?> get props => [];
}

