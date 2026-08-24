import 'package:general/src/core/utils/methods.dart';

import '../../domain/entities/colors_entity.dart';

/* class ColorsModel extends ColorsEntity {
  const ColorsModel({
    super.primaryColor,
    super.background,
    super.bottomNav,
    super.textHeaderColor,
    super.buttonTextColor,
  });

  factory ColorsModel.fromJson(Map<String, dynamic> json) => ColorsModel(
        // New fields
        primaryColor: parseValue<String>(json['primary_color'], ''),
        background: json['background'] != null
            ? BackgroundDataModel.fromJson(json['background'])
            : null,
        bottomNav: json['bottom_nav']['bottom_color'] != null &&
                json['bottom_nav']['active_color'] != null &&
                json['bottom_nav']['inactive_color'] != null
            ? BottomNavColorsModel.fromJson(json['bottom_nav'])
            : null,
        textHeaderColor: parseValue<String>(json['text_header_color'], ''),
        buttonTextColor: parseValue<String>(json['button_text_color'], ''),
      );
} */

class ColorsModel extends ColorsEntity {
  const ColorsModel({
    super.primaryColor,
    super.background,
    super.bottomNav,
    super.textHeaderColor,
    super.buttonTextColor,
  });

  factory ColorsModel.fromJson(Map<String, dynamic> json) {

    final bottomColor =
    parseValue<String>(json['bottom_nav']?['bottom_color'], '');
    final activeColor =
    parseValue<String>(json['bottom_nav']?['active_color'], '');
    final inactiveColor =
    parseValue<String>(json['bottom_nav']?['inactive_color'], '');



    final isAnyColorValid =
        (bottomColor.isNotEmpty && bottomColor.toLowerCase() != '#000000') ||
            (activeColor.isNotEmpty && activeColor.toLowerCase() != '#000000') ||
            (inactiveColor.isNotEmpty && inactiveColor.toLowerCase() != '#000000');


    return ColorsModel(
      primaryColor: parseValue<String>(json['primary_color'], ''),
      background: json['background'] != null
          ? BackgroundDataModel.fromJson(json['background'])
          : null,
      bottomNav: isAnyColorValid
          ? BottomNavColorsModel(
        bottomColor: bottomColor,
        activeColor: activeColor,
        inactiveColor: inactiveColor,
      )
          : null,
      textHeaderColor: parseValue<String>(json['text_header_color'], ''),
      buttonTextColor: parseValue<String>(json['button_text_color'], ''),
    );
  }}

class BackgroundDataModel extends BackgroundDataEntity {
  const BackgroundDataModel({
    super.value,
    super.type,
  });

  factory BackgroundDataModel.fromJson(Map<String, dynamic> json) =>
      BackgroundDataModel(
        value: parseValue<String>(json['value'], ''),
        type: parseValue<String>(json['type'], ''),
      );
}

class BottomNavColorsModel extends BottomNavColorsEntity {
  const BottomNavColorsModel({
    super.bottomColor,
    super.activeColor,
    super.inactiveColor,
  });

  factory BottomNavColorsModel.fromJson(Map<String, dynamic> json) =>
      BottomNavColorsModel(
        bottomColor: parseValue<String>(json['bottom_color'], ''),
        activeColor: parseValue<String>(json['active_color'], ''),
        inactiveColor: parseValue<String>(json['inactive_color'], ''),
      );
}
