import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../logic/time_engine.dart';
import '../models/timetable_data.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      tzdata.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin
          .initialize(initSettings)
          .timeout(const Duration(seconds: 3));
      _initialized = true;
    } catch (_) {}
  }

  Future<bool> requestPermission() async {
    try {
      await init();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) return true;
      final granted = await android
          .requestNotificationsPermission()
          .timeout(const Duration(seconds: 5), onTimeout: () => false);
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<int> syncSchedule(UserPrefs prefs) async {
    try {
      await init();
      await _plugin.cancelAll().timeout(const Duration(seconds: 3));
      if (!prefs.notifyEnabled) return 0;

      final now = tz.TZDateTime.now(tz.local);
      var scheduledCount = 0;
      var id = 100;

      for (final day in TimetableData.weekdays) {
        final slots = TimetableData.schedule[day] ?? const [];
        for (final slot in slots) {
          final isClass = TimetableData.isClassSlot(slot, prefs);
          if (!isClass && !prefs.notifyBreaks) continue;
          final resolved = TimetableData.resolve(slot, prefs);
          if (resolved.subject.type == SlotType.free) continue;

          final startMin = TimeEngine.toMin(slot.start);
          final notifyMin = startMin - prefs.notifyMinutesBefore;
          final h = notifyMin ~/ 60;
          final m = notifyMin % 60;

          var target = _nextWeekdayTime(now, day, h, m);
          if (target.isBefore(now)) {
            target = target.add(const Duration(days: 7));
          }

          final title = isClass
              ? '${resolved.displayShort} in ${prefs.notifyMinutesBefore}m'
              : '${resolved.displayShort} soon';
          final body =
              '${resolved.displayName} · ${TimeEngine.formatTime(slot.start, prefs.is24Hour)} – ${TimeEngine.formatTime(slot.end, prefs.is24Hour)}';

          try {
            await _plugin
                .zonedSchedule(
                  id++,
                  title,
                  body,
                  target,
                  const NotificationDetails(
                    android: AndroidNotificationDetails(
                      'timetable_classes',
                      'Class Reminders',
                      channelDescription:
                          'Upcoming classes and timetable alerts',
                      importance: Importance.high,
                      priority: Priority.high,
                    ),
                  ),
                  androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
                  uiLocalNotificationDateInterpretation:
                      UILocalNotificationDateInterpretation.absoluteTime,
                  matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
                )
                .timeout(const Duration(seconds: 2));
            scheduledCount++;
          } catch (_) {}
        }
      }
      return scheduledCount;
    } catch (_) {
      return 0;
    }
  }

  tz.TZDateTime _nextWeekdayTime(
    tz.TZDateTime from,
    int weekday,
    int hour,
    int minute,
  ) {
    var daysAhead = (weekday - from.weekday) % 7;
    if (daysAhead < 0) daysAhead += 7;
    final base = tz.TZDateTime(
      tz.local,
      from.year,
      from.month,
      from.day,
      hour,
      minute,
    ).add(Duration(days: daysAhead));
    return base;
  }
}
