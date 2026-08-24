import 'package:hive/hive.dart';

class BeautyFilterPreferences {
  static const String _boxName = 'beauty_filters';
  static const String _beautyFilterKey = 'last_used_beauty_filter';
  static const String _beautyFilterValueKey = 'last_used_beauty_filter_value';

  static Future<void> init() async {
    await Hive.openBox(_boxName);
  }

  static Future<void> saveLastUsedFilter(
      String filterName, double value) async {
    final box = await Hive.openBox(_boxName);
    await box.put(_beautyFilterKey, filterName);
    await box.put(_beautyFilterValueKey, value);
  }

  static Future<Map<String, dynamic>?> getLastUsedFilter() async {
    final box = await Hive.openBox(_boxName);
    final filterName = box.get(_beautyFilterKey) as String?;
    final filterValue = box.get(_beautyFilterValueKey) as double?;

    if (filterName != null && filterValue != null) {
      return {
        'name': filterName,
        'value': filterValue,
      };
    }
    return null;
  }
}
