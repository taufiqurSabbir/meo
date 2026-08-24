// Flutter imports:
import 'package:flutter/material.dart';
import 'package:general/src/features/room_live/compnents/effect/internal/beauty_ability/zego_beauty_type.dart';
import 'package:general/src/features/room_live/compnents/effect/zego_effects_service.dart';
import 'package:general/zego/zego_uikit/src/components/defines.dart';
import 'package:general/src/features/room_live/compnents/effect/internal/beauty_ability/zego_beauty_item.dart';
import 'beauty_filter_preferences.dart';
import 'zego_beauty_data.dart';
import 'zego_beauty_effect_sheet.dart';

class ZegoBeautyEffectButton extends StatefulWidget {
  const ZegoBeautyEffectButton({
    super.key,
    this.iconSize,
    this.buttonSize,
    this.icon,
    this.onPressed,
  });

  final Size? iconSize;
  final Size? buttonSize;
  final ButtonIcon? icon;

  ///  You can do what you want after pressed.
  final void Function()? onPressed;

  @override
  State<StatefulWidget> createState() => _ZegoBeautyEffectButtonState();
}

class _ZegoBeautyEffectButtonState extends State<ZegoBeautyEffectButton> {
  @override
  void initState() {
    super.initState();
    _loadLastUsedFilter();

    // Listen for changes in beauty settings
    selectedEffectTypeNotifier.addListener(_onBeautyTypeChanged);
    selectedModelNotifier.addListener(_onModelChanged);
  }

  @override
  void dispose() {
    selectedEffectTypeNotifier.removeListener(_onBeautyTypeChanged);
    selectedModelNotifier.removeListener(_onModelChanged);
    super.dispose();
  }

  void _onBeautyTypeChanged() {
    if (selectedEffectTypeNotifier.value == ZegoBeautyType.beautyNone) return;

    final beautyAbility = EffectsService
        .instance.beautyAbilities[selectedEffectTypeNotifier.value];
    if (beautyAbility != null) {
      _saveCurrentFilter(
        selectedEffectTypeNotifier.value.toString(),
        beautyAbility.currentValue.toDouble(),
      );
    }
  }

  void _onModelChanged() {
    final model = selectedModelNotifier.value;
    if (model.type == ZegoEffectModelType.basic ||
        model.type == ZegoEffectModelType.advanced) {
      final beautyAbility =
          EffectsService.instance.beautyAbilities[model.items.first];
      if (beautyAbility != null) {
        _saveCurrentFilter(
          model.type.toString(),
          beautyAbility.currentValue.toDouble(),
        );
      }
    }
  }

  Future<void> _loadLastUsedFilter() async {
    final lastFilter = await BeautyFilterPreferences.getLastUsedFilter();
    if (lastFilter != null) {
      try {
        final type = ZegoBeautyType.values.firstWhere(
          (e) => e.toString() == lastFilter['name'],
          orElse: () => ZegoBeautyType.beautyBasicSmoothing,
        );

        // Set the beauty effect value
        final beautyAbility = EffectsService.instance.beautyAbilities[type];
        if (beautyAbility != null) {
          beautyAbility.currentValue = lastFilter['value'].toInt();
        }

        // Update the UI state
        selectedEffectTypeNotifier.value = type;

        // Find and select the corresponding model
        final models = ZegoBeautyData.data();
        final model = models.firstWhere(
          (m) => m.items.contains(type),
          orElse: () => models.first,
        );
        selectedModelNotifier.value = model;
      } catch (e) {
        debugPrint('Error applying saved beauty filter: $e');
      }
    }
  }

  Future<void> _saveCurrentFilter(String filterName, double value) async {
    await BeautyFilterPreferences.saveLastUsedFilter(filterName, value);
  }

  @override
  Widget build(BuildContext context) {
    final containerSize = widget.buttonSize ?? const Size(96, 96);
    final sizeBoxSize = widget.iconSize ?? const Size(56, 56);
    return GestureDetector(
      onTap: () {
        widget.onPressed?.call();
      },
      child: Container(
        width: containerSize.width,
        height: containerSize.height,
        decoration: BoxDecoration(
          color: widget.icon?.backgroundColor ??
              const Color(0xff2C2F3E).withOpacity(0.6),
          shape: BoxShape.circle,
        ),
        child: SizedBox.fromSize(
          size: sizeBoxSize,
          child: widget.icon?.icon ??
              const Image(
                image: AssetImage('assets/icons/toolbar_beauty.png'),
              ),
        ),
      ),
    );
  }
}
