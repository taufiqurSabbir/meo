part of 'colors_bloc.dart';

sealed class ColorsEvent extends Equatable {
  const ColorsEvent();

  @override
  List<Object?> get props => [];
}

final class FetchColorsEvent extends ColorsEvent {
  const FetchColorsEvent();

  @override
  List<Object?> get props => [];
}
