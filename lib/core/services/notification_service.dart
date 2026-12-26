import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../data/models/user_progress_model.dart';

/// Persistent local notification scheduler supporting daily Headway reminders
/// and "Don't Stop Until Done" 2-hour follow-up nagging notifications.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // Notification IDs
  static const int idMorning = 101;
  static const int idMidday = 102;
  static const int idEvening = 103;
  static const int idReview = 104;

  // Persistent nagging check IDs (10:00, 15:00, 20:00, 21:30)
  static const List<int> naggingIds = [201, 202, 203, 204];
  static const int idTest = 999;

  static const String _channelId = 'headway_mastery_daily_channel';
  static const String _channelName = 'Headway Kundalik Eslatmalar';
  static const String _channelDesc =
      '25 kunlik ingliz tili darslari va bajarmaguncha eslatib turish tizimi';

  Future<void> init() async {
    if (_initialized || kIsWeb) return;

    try {
      tz_data.initializeTimeZones();
      _configureTimezone();

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );

      await _plugin.initialize(settings);
      _initialized = true;
    } catch (_) {
      // Safe fallback on unsupported platforms or test environments.
    }
  }

  void _configureTimezone() {
    try {
      // Default to Asia/Tashkent when device offset matches UTC+5, else pick matching location.
      final nowOffset = DateTime.now().timeZoneOffset;
      if (nowOffset.inHours == 5 && nowOffset.inMinutes == 300) {
        tz.setLocalLocation(tz.getLocation('Asia/Tashkent'));
        return;
      }
      for (final loc in tz.timeZoneDatabase.locations.values) {
        if (loc.currentTimeZone.offset == nowOffset.inMilliseconds) {
          tz.setLocalLocation(loc);
          return;
        }
      }
      tz.setLocalLocation(tz.getLocation('Asia/Tashkent'));
    } catch (_) {
      // Fallback to UTC if timezone database lookup fails.
    }
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    try {
      final notifStatus = await Permission.notification.request();
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
      }
      return notifStatus.isGranted;
    } catch (_) {
      return false;
    }
  }

  NotificationDetails _details({bool highPriority = true}) {
    final android = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: highPriority ? Importance.max : Importance.high,
      priority: highPriority ? Priority.high : Priority.defaultPriority,
      ticker: 'Headway Mastery AI',
    );
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    return NotificationDetails(android: android, iOS: ios);
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute,
      {bool skipToday = false}) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (skipToday || scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  /// Reschedules all daily notifications + nagging follow-ups based on current
  /// settings and whether today's mission is already completed.
  Future<void> syncSchedule({
    required ReminderSettings settings,
    required bool isTodayMissionComplete,
    required int currentDay,
    required int completedTodayCount,
    required int totalTodayCount,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await init();
    }
    if (!_initialized) return;

    try {
      await _plugin.cancelAll();
      if (!settings.enabled) return;

      final remaining = (totalTodayCount - completedTodayCount).clamp(0, 3);

      // 4 primary daily reminders (always scheduled daily)
      await _scheduleDaily(
        id: idMorning,
        hour: settings.morningHour,
        minute: settings.morningMinute,
        title: 'Headway Mastery AI • $currentDay-kun',
        body: 'Ertalabki dars: Bugungi 1-mavzuni boshlang!',
      );
      await _scheduleDaily(
        id: idMidday,
        hour: settings.middayHour,
        minute: settings.middayMinute,
        title: 'Tushlik eslatmasi • $currentDay-kun',
        body: 'Tushlik eslatmasi: 2-mavzuni tugatish vaqti keldi.',
      );
      await _scheduleDaily(
        id: idEvening,
        hour: settings.eveningHour,
        minute: settings.eveningMinute,
        title: 'Kechki dars • $currentDay-kun',
        body: 'Kechki dars: 3-mavzu va mashqlarni yakunlang.',
      );
      await _scheduleDaily(
        id: idReview,
        hour: settings.reviewHour,
        minute: settings.reviewMinute,
        title: 'Yakuniy tekshiruv • $currentDay-kun',
        body: 'Yakuniy tekshiruv: Bugungi $totalTodayCount ta mavzuni takrorlang.',
      );

      // Persistent nagging reminders (10:00, 15:00, 20:00, 21:30).
      // If today's mission is ALREADY complete, skip today and only schedule for tomorrow!
      if (settings.persistentNaggingEnabled) {
        final naggingSlots = <(int, int, int, String)>[
          (
            naggingIds[0],
            10,
            0,
            'Hali $remaining ta mavzu qoldi! 15 daqiqa ajrating va streakni saqlang 🔥',
          ),
          (
            naggingIds[1],
            15,
            0,
            'Bugungi maqsad hali tugamadi ($completedTodayCount/$totalTodayCount). Davom etamiz! ⚡',
          ),
          (
            naggingIds[2],
            20,
            0,
            "Diqqat! Bugun yana $remaining ta mavzuni yakunlash kerak. To'xtamang!",
          ),
          (
            naggingIds[3],
            21,
            30,
            "Oxirgi imkoniyat! $currentDay-kun topshirig'ini yakunlab streakni asrab qoling!",
          ),
        ];

        for (final slot in naggingSlots) {
          await _scheduleDaily(
            id: slot.$1,
            hour: slot.$2,
            minute: slot.$3,
            title: "Bajarmaguncha to'xtamaymiz!",
            body: slot.$4,
            skipToday: isTodayMissionComplete,
          );
        }
      }
    } catch (_) {
      // Ignore scheduling failures when exact alarms or permissions are restricted.
    }
  }

  /// Immediately cancels today's remaining nagging notifications when today's
  /// mission is completed.
  Future<void> cancelTodayNagging({
    required ReminderSettings settings,
    required int currentDay,
    required int totalTodayCount,
  }) async {
    if (kIsWeb || !_initialized) return;
    for (final id in naggingIds) {
      await _plugin.cancel(id);
    }
    // Re-sync so tomorrow's nagging schedule stays armed.
    await syncSchedule(
      settings: settings,
      isTodayMissionComplete: true,
      currentDay: currentDay,
      completedTodayCount: totalTodayCount,
      totalTodayCount: totalTodayCount,
    );
  }

  Future<void> _scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    bool skipToday = false,
  }) async {
    final target = _nextInstanceOfTime(hour, minute, skipToday: skipToday);
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      target,
      _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Sends an instant test notification ("Eslatmani sinash").
  Future<bool> sendTestNotification({
    required int currentDay,
    required int completedToday,
    required int totalToday,
  }) async {
    if (kIsWeb) return false;
    if (!_initialized) {
      await init();
    }
    if (!_initialized) return false;
    try {
      await requestPermissions();
      await _plugin.show(
        idTest,
        'Headway Mastery AI • Sinov eslatmasi ✅',
        'Bugun $currentDay-kun ($completedToday/$totalToday mavzu bajarildi). Ajoyib davom etyapsiz!',
        _details(highPriority: true),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
