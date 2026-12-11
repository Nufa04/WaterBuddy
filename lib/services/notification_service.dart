
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService instance =
  NotificationService._();

  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const int reminderId = 1;
  static const int testId = 2;

  // ==========================================
  // INITIALIZE NOTIFICATION SERVICE
  // ==========================================

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    final localTimezone =
    await FlutterTimezone.getLocalTimezone();

    final String timezoneName =
        localTimezone.identifier;

    // Fix GMT and UTC timezone issue
    final String normalizedTimezone =
    timezoneName == 'GMT' ||
        timezoneName == 'UTC'
        ? 'Etc/UTC'
        : timezoneName;

    tz.setLocalLocation(
      tz.getLocation(normalizedTimezone),
    );

    const androidSettings =
    AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(
      settings: settings,
    );

    _initialized = true;
  }

  // ==========================================
  // ANDROID NOTIFICATION PERMISSION
  // ==========================================

  Future<bool> requestPermission() async {
    await initialize();

    final androidPlugin =
    _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) return false;

    final granted =
    await androidPlugin.requestNotificationsPermission();

    if (granted == false) return false;

    return await androidPlugin.areNotificationsEnabled()
        ?? false;
  }

  // ==========================================
  // EXACT ALARM PERMISSION
  // ==========================================

  Future<bool> requestExactAlarmPermission() async {
    await initialize();

    final androidPlugin =
    _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) return false;

    final canSchedule =
    await androidPlugin.canScheduleExactNotifications();

    if (canSchedule == true) {
      return true;
    }

    await androidPlugin.requestExactAlarmsPermission();

    return await androidPlugin
        .canScheduleExactNotifications()
        ?? false;
  }

  // ==========================================
  // NOTIFICATION APPEARANCE
  // ==========================================

  NotificationDetails get notificationDetails {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'waterbuddy_reminders',
        'WaterBuddy Reminders',

        channelDescription:
        'Personal daily water reminders',

        importance: Importance.high,
        priority: Priority.high,

        playSound: true,
        enableVibration: true,
      ),
    );
  }

  // ==========================================
  // INTERNAL TEST NOTIFICATION
  // ==========================================

  Future<void> showTestNotification() async {
    await initialize();

    final granted = await requestPermission();

    if (!granted) {
      throw Exception(
        'Please allow notification permission.',
      );
    }

    await _plugin.show(
      id: testId,

      title: 'WaterBuddy',

      body: 'Your water reminder is working!',

      notificationDetails: notificationDetails,
    );
  }

  // ==========================================
  // CALCULATE NEXT REMINDER TIME
  // ==========================================

  tz.TZDateTime nextReminderTime(
      int hour,
      int minute,
      ) {
    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Schedule for tomorrow if time has passed
    if (!scheduledDate.isAfter(now)) {
      scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + 1,
        hour,
        minute,
      );
    }

    return scheduledDate;
  }

  // ==========================================
  // SCHEDULE AUTOMATIC DAILY REMINDER
  // ==========================================

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    await initialize();

    // Check notification permission
    final notificationGranted =
    await requestPermission();

    if (!notificationGranted) {
      throw Exception(
        'Please allow notification permission.',
      );
    }

    // Check exact alarm permission
    final exactAlarmGranted =
    await requestExactAlarmPermission();

    if (!exactAlarmGranted) {
      throw Exception(
        'Please allow alarms and reminders '
            'in Android Settings, then save again.',
      );
    }

    final scheduledDate = nextReminderTime(
      hour,
      minute,
    );

    // Schedule exact daily reminder
    await _plugin.zonedSchedule(
      id: reminderId,

      title: 'WaterBuddy Reminder',

      body: 'Time for a water break! '
          'Take a moment to drink some water.',

      scheduledDate: scheduledDate,

      notificationDetails: notificationDetails,

      androidScheduleMode:
      AndroidScheduleMode.exactAllowWhileIdle,

      matchDateTimeComponents:
      DateTimeComponents.time,
    );
  }

  // ==========================================
  // CANCEL DAILY REMINDER
  // ==========================================

  Future<void> cancelReminder() async {
    await initialize();

    await _plugin.cancel(
      id: reminderId,
    );
  }
}
