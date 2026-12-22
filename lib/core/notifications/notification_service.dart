import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../features/settings/data/settings_repository.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int revisionReminderId = 1001;
  static const int newWordReminderId = 1002;

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(settings: initializationSettings);
    _initialized = true;
  }

  /// Requests permission when the user enables reminders.
  /// A denial does not prevent the app from being used.
  Future<bool> requestPermissions() async {
    await initialize();

    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();

      final androidGranted = await android?.requestNotificationsPermission();

      final iosGranted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Platforms without a permission API can still schedule reminders.
      return androidGranted ?? iosGranted ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<void> syncSettings(ReminderSettings settings) async {
    await initialize();

    // Cancel and recreate each reminder independently.
    await _plugin.cancel(id: revisionReminderId);
    await _plugin.cancel(id: newWordReminderId);

    if (settings.revisionEnabled) {
      await _scheduleDailyReminder(
        id: revisionReminderId,
        title: 'Time to revise',
        body: 'Review the words that are due in WordLoom today.',
        minutesAfterMidnight: settings.revisionMinutes,
        channelId: 'revision_reminders',
        channelName: 'Revision reminders',
      );
    }

    if (settings.newWordEnabled) {
      await _scheduleDailyReminder(
        id: newWordReminderId,
        title: 'Add a new word',
        body: 'Take a moment to grow your vocabulary with WordLoom.',
        minutesAfterMidnight: settings.newWordMinutes,
        channelId: 'new_word_reminders',
        channelName: 'New-word reminders',
      );
    }
  }

  Future<void> _scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int minutesAfterMidnight,
    required String channelId,
    required String channelName,
  }) async {
    if (minutesAfterMidnight < 0 || minutesAfterMidnight >= 24 * 60) {
      throw ArgumentError('Reminder time must be between 00:00 and 23:59.');
    }

    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      minutesAfterMidnight ~/ 60,
      minutesAfterMidnight % 60,
    );

    // If today's reminder time has passed, schedule the next one
    // for tomorrow at the configured local time.
    if (!scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const darwinDetails = DarwinNotificationDetails();

    final notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'Daily WordLoom reminders',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: darwinDetails,
    );

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelAllReminders() async {
    await initialize();
    await _plugin.cancel(id: revisionReminderId);
    await _plugin.cancel(id: newWordReminderId);
  }
}
