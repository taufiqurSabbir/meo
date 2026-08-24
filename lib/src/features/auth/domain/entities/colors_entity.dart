
import '../../../../../reels_viewer/reels_viewer.dart';
import 'package:equatable/equatable.dart';

class ColorsEntity extends Equatable {


  // New params
  final String? primaryColor;
  final BackgroundDataEntity? background; // Nested object
  final BottomNavColorsEntity? bottomNav; // Nested object
  final String? textHeaderColor;
  final String? buttonTextColor;

  const ColorsEntity({

    this.primaryColor,
    this.background,
    this.bottomNav,
    this.textHeaderColor,
    this.buttonTextColor,
  });

  @override
  List<Object?> get props => [

    primaryColor,
    background,
    bottomNav,
    textHeaderColor,
    buttonTextColor,
  ];
}

class BackgroundDataEntity extends Equatable {
  final String? value; // color or URL
  final String? type;  // "color" or "image"

  const BackgroundDataEntity({this.value, this.type});

  @override
  List<Object?> get props => [value, type];
}

class BottomNavColorsEntity extends Equatable {
  final String? bottomColor;
  final String? activeColor;
  final String? inactiveColor;

  const BottomNavColorsEntity({
    this.bottomColor,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  List<Object?> get props => [bottomColor, activeColor, inactiveColor];
}
