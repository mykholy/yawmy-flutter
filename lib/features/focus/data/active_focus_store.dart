import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/focus_session.dart';

abstract interface class ActiveFocusStore {
  Future<FocusSession?> load();
  Future<void> save(FocusSession session);
}

class LocalActiveFocusStore implements ActiveFocusStore {
  LocalActiveFocusStore(this.preferences);
  final SharedPreferencesAsync preferences;
  static const key = 'yawmy.active-focus.v1';

  @override
  Future<FocusSession?> load() async {
    final raw = await preferences.getString(key);
    return raw == null
        ? null
        : FocusSession.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  @override
  Future<void> save(FocusSession session) =>
      preferences.setString(key, jsonEncode(session.toJson()));
}

final activeFocusStoreProvider = Provider<ActiveFocusStore>(
  (ref) => LocalActiveFocusStore(SharedPreferencesAsync()),
);
