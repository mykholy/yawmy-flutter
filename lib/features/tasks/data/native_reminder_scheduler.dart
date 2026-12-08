import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../domain/reminder_scheduler.dart';

/// Uses persistent, collision-free notification IDs rather than Dart hashCode.
class ReminderIds {
  ReminderIds(this.storage);
  final SharedPreferencesAsync storage;
  static const key = 'yawmy.reminder-ids.v1';

  Future<Map<String, int>> _load() async {
    final raw = await storage.getString(key);
    if (raw == null) return {};
    return Map<String, int>.from(jsonDecode(raw) as Map);
  }

  Future<Set<String>> knownTaskIds() async => (await _load()).keys.toSet();

  Future<int?> find(String taskId) async => (await _load())[taskId];

  Future<int> allocate(String taskId) async {
    final ids = await _load();
    final existing = ids[taskId];
    if (existing != null) return existing;
    final used = ids.values.toSet();
    var id = 1;
    while (used.contains(id)) {
      id++;
    }
    ids[taskId] = id;
    await storage.setString(key, jsonEncode(ids));
    return id;
  }
}

class NativeReminderScheduler implements RecoverableReminderScheduler {
  NativeReminderScheduler(this.plugin, this.ids);
  final FlutterLocalNotificationsPlugin plugin;
  final ReminderIds ids;
  Future<void>? _initialization;

  @override
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _initialize() async {
    if (!supported) {
      throw UnsupportedError('Native reminders require Android or iOS');
    }
    try {
      await (_initialization ??= _setup());
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  Future<void> _setup() async {
    tzdata.initializeTimeZones();
    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  Future<Set<String>> knownTaskIds() => ids.knownTaskIds();

  @override
  Future<bool> permissionGranted() async {
    if (!supported) return false;
    await _initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    }
    final permissions =
        await plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.checkPermissions();
    return permissions?.isEnabled ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    if (!supported) return false;
    await _initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    return await plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true, badge: true) ??
        false;
  }

  @override
  Future<void> schedule({
    required String taskId,
    required String title,
    required DateTime at,
  }) async {
    await _initialize();
    final id = await ids.allocate(taskId);
    await plugin.zonedSchedule(
      id,
      title,
      null,
      tz.TZDateTime.from(at, tz.UTC),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'yawmy_tasks',
          'Task reminders',
          importance: Importance.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: taskId,
    );
  }

  @override
  Future<void> cancel(String taskId) async {
    if (!supported) return;
    await _initialize();
    final id = await ids.find(taskId);
    if (id != null) await plugin.cancel(id);
  }
}
