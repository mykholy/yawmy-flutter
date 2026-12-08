import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/focus_record.dart';

class LocalFocusHistory implements FocusHistoryRepository {
  LocalFocusHistory(this.preferences);
  final SharedPreferencesAsync preferences;
  static const key = 'yawmy.focus-history.v1';

  @override
  Future<List<FocusRecord>> load() async {
    final raw = await preferences.getString(key);
    if (raw == null) return const [];
    return List.unmodifiable(
      (jsonDecode(raw) as List<Object?>).map(
        (item) => FocusRecord.fromJson(item as Map<String, Object?>),
      ),
    );
  }

  @override
  Future<void> save(List<FocusRecord> records) => preferences.setString(
    key,
    jsonEncode(records.map((record) => record.toJson()).toList()),
  );
}
