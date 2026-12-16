import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _prefEnabledKey = 'wardi_notifications_enabled';
  static const String _prefHourKey = 'wardi_reminder_hour';
  static const String _prefMinuteKey = 'wardi_reminder_minute';

  static const int _dailyReminderNotificationId = 1001;

  /// Initialize notifications plugin, channels, and timezone
  static Future<void> init() async {
    tz.initializeTimeZones();
    _configureLocalTimezone();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        debugPrint('[NotificationService] Notification clicked: ${details.payload}');
      },
    );

    // Request permissions
    await requestPermission();

    // Check if daily reminder was enabled and re-schedule on startup
    final enabled = await isReminderEnabled();
    if (enabled) {
      final time = await getReminderTime();
      await scheduleDailyOutfitReminder(hour: time.hour, minute: time.minute);
    }
  }

  /// Sets `tz.local` to match the device's current UTC offset and timezone abbreviation
  /// so scheduled notifications fire at the exact local wall-clock hour.
  static void _configureLocalTimezone() {
    try {
      final now = DateTime.now();
      final offsetMs = now.timeZoneOffset.inMilliseconds;
      final localName = now.timeZoneName;

      tz.Location? matched;
      for (final loc in tz.timeZoneDatabase.locations.values) {
        final current = loc.currentTimeZone;
        if (current.offset == offsetMs) {
          matched ??= loc;
          if (current.abbreviation == localName) {
            matched = loc;
            break;
          }
        }
      }
      if (matched != null) {
        tz.setLocalLocation(matched);
        debugPrint('[NotificationService] Local timezone set to: ${matched.name} ($localName)');
      }
    } catch (e) {
      debugPrint('[NotificationService] Could not configure local timezone: $e');
    }
  }

  /// Request permissions for Android 13+ and iOS
  static Future<bool> requestPermission() async {
    final android = _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }

    final ios = _notificationsPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final granted = await ios.requestPermissions(alert: true, badge: true, sound: true);
      return granted ?? false;
    }

    return true;
  }

  // ─── Settings Persistence ──────────────────────────────────────────────────
  static Future<bool> isReminderEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefEnabledKey) ?? true;
  }

  static Future<void> setReminderEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefEnabledKey, enabled);
    if (enabled) {
      final time = await getReminderTime();
      await scheduleDailyOutfitReminder(hour: time.hour, minute: time.minute);
    } else {
      await cancelDailyReminder();
    }
  }

  static Future<TimeOfDay> getReminderTime() async {
    final prefs = await SharedPreferences.getInstance();
    final hour = prefs.getInt(_prefHourKey) ?? 8; // Default 08:30 AM
    final minute = prefs.getInt(_prefMinuteKey) ?? 30;
    return TimeOfDay(hour: hour, minute: minute);
  }

  static Future<void> setReminderTime(TimeOfDay time, {bool isArabic = true}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefHourKey, time.hour);
    await prefs.setInt(_prefMinuteKey, time.minute);

    final enabled = await isReminderEnabled();
    if (enabled) {
      await scheduleDailyOutfitReminder(hour: time.hour, minute: time.minute, isArabic: isArabic);
    }
  }

  // ─── Show Instant Notification ─────────────────────────────────────────────
  static Future<void> showInstantNotification({
    required String title,
    required String body,
    int id = 0,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'wardi_general_channel',
      'إشعارات واردي العامة',
      channelDescription: 'تنبيهات وإشعارات الأناقة وتنسيق الإطلالات',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      color: Color(0xFFC48B71),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _notificationsPlugin.show(
      id,
      title,
      body,
      details,
      payload: payload,
    );
  }

  // ─── Schedule Daily Outfit Reminder ─────────────────────────────────────────
  static Future<void> scheduleDailyOutfitReminder({
    required int hour,
    required int minute,
    bool isArabic = true,
  }) async {
    await cancelDailyReminder();

    const androidDetails = AndroidNotificationDetails(
      'wardi_daily_channel',
      'تذكير إطلالة اليوم',
      channelDescription: 'تذكير يومي باختيار وتنسيق إطلالة اليوم',
      importance: Importance.max,
      priority: Priority.high,
      color: Color(0xFFC48B71),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // If the scheduled time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final title = isArabic ? 'إطلالة اليوم ✨ | واردي' : "Today's Look ✨ | WARDI";
    final body = isArabic
        ? 'صباح الأناقة! حان موعد اختيار وتنسيق إطلالتكِ المناسبة ليومكِ 👗'
        : 'Good morning! Time to coordinate your chic look for today 👗';

    await _notificationsPlugin.zonedSchedule(
      _dailyReminderNotificationId,
      title,
      body,
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Repeats daily at this exact time!
      payload: 'daily_reminder',
    );

    debugPrint('[NotificationService] Daily reminder scheduled at $hour:$minute');
  }

  // ─── Schedule Specific Outfit Reminder for Date & Time ──────────────────────
  static Future<void> scheduleOutfitReminderOnDate({
    required int id,
    required DateTime date,
    required TimeOfDay time,
    required String outfitName,
    bool isArabic = true,
  }) async {
    final scheduledDate = tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
      return; // Cannot schedule in the past
    }

    const androidDetails = AndroidNotificationDetails(
      'wardi_outfit_calendar_channel',
      'تنبيهات تقويم الأطقم',
      channelDescription: 'تذكير بمواعيد ارتداء الأطقم المجدولة',
      importance: Importance.max,
      priority: Priority.high,
      color: Color(0xFFC48B71),
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
    );

    final title = isArabic
        ? 'موعد إطلالتكِ المجدولة 👗✨'
        : 'Your Scheduled Outfit 👗✨';
    final body = isArabic
        ? 'حان وقت ارتداء: "$outfitName"! نتمنى لكِ يوماً متألقاً 🌟'
        : 'Time for look: "$outfitName"! Have a wonderful day 🌟';

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'scheduled_outfit_$id',
    );
  }

  static Future<void> cancelDailyReminder() async {
    await _notificationsPlugin.cancel(_dailyReminderNotificationId);
  }

  static Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }
}
