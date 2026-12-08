import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/app_preferences.dart';

class LocalPreferencesRepository implements PreferencesRepository {
  LocalPreferencesRepository(this.preferences);
  final SharedPreferencesAsync preferences;
  static const key = 'yawmy.preferences.v1';

  @override
  Future<AppPreferences> load() async {
    final raw = await preferences.getString(key);
    if (raw == null) return const AppPreferences();
    return AppPreferences.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  @override
  Future<void> save(AppPreferences value) =>
      preferences.setString(key, jsonEncode(value.toJson()));
}
