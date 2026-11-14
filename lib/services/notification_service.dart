import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../database/database_helper.dart';
import '../models/adherence_log.dart';
import '../models/medication.dart';

/// Offline-First Notification and Alarm Service for MedRemind.
/// Handles Android local notification initialization, Android 13+ permission requests,
/// and exact daily repeating alarms using `flutter_local_notifications` and `timezone`.
class NotificationService {
  // Singleton pattern
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();
  factory NotificationService() => instance;

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// High-priority notification channel dedicated to medication alarms with sound + vibration
  static const AndroidNotificationChannel _alarmChannel = AndroidNotificationChannel(
    'medremind_alarms_channel',
    'Medication Alarms (Sound & Vibration)',
    description: 'High-priority daily medication alarms with sound and vibration',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  /// Discreet / Exam / Meeting notification channel (Silent + Repeating Vibration pattern)
  static final AndroidNotificationChannel _discreetChannel = AndroidNotificationChannel(
    'medremind_discreet_channel',
    'Discreet Reminders (Silent & Repeating Vibration)',
    description: 'Silent medication reminders with distinctive repeating vibration pulses for meetings/exams',
    importance: Importance.high,
    playSound: false,
    enableVibration: true,
    // Alternating delay and vibration: wait 0ms, vibrate 800ms, pause 400ms, vibrate 800ms, pause 400ms, vibrate 1200ms
    vibrationPattern: Int64List.fromList([0, 800, 400, 800, 400, 1200]),
  );

  /// Returns true if a local notifications platform plugin is registered in the current runtime.
  bool get isPlatformAvailable {
    if (kIsWeb) return false;
    try {
      // Accessing FlutterLocalNotificationsPlatform.instance throws LateInitializationError
      // if no native platform plugin was registered (e.g. in headless unit tests).
      // ignore: unnecessary_statements
      FlutterLocalNotificationsPlatform.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Initializes timezone database and Android notification settings.
  Future<void> initialize() async {
    if (_isInitialized) return;

    // 1. Initialize timezone database for exact local scheduling
    tz.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      final String timeZoneName = info.identifier;
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (_) {
      try {
        final String currentTimeZone = DateTime.now().timeZoneName;
        tz.setLocalLocation(tz.getLocation(currentTimeZone));
      } catch (_) {
        tz.setLocalLocation(tz.local);
      }
    }

    if (!isPlatformAvailable) {
      _isInitialized = true;
      return;
    }

    // 2. Android specific initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        debugPrint('Notification tapped with payload: ${response.payload}, actionId: ${response.actionId}');
        if (response.payload != null && response.actionId != null) {
          await _handleNotificationAction(response.payload!, response.actionId!);
        }
      },
    );

    // 3. Create high-importance notification channels for Android 8.0+ (API 26+)
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final androidImplementation = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidImplementation?.createNotificationChannel(_alarmChannel);
      await androidImplementation?.createNotificationChannel(_discreetChannel);
    }

    _isInitialized = true;
  }

  /// Explicitly requests 'exact alarm' and 'notification' permissions on Android 13+ (API 33+).
  /// Returns a map with the granted statuses.
  Future<Map<String, bool>> requestPermissions() async {
    if (!isPlatformAvailable || kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return {'notifications': true, 'exactAlarms': true};
    }

    final androidImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation == null) {
      return {'notifications': false, 'exactAlarms': false};
    }

    // 1. Request POST_NOTIFICATIONS permission for Android 13+ (API 33+)
    final bool? notificationsGranted =
        await androidImplementation.requestNotificationsPermission();

    // 2. Request SCHEDULE_EXACT_ALARM permission for Android 13+ / 14+ (API 33+/34+)
    final bool? exactAlarmsGranted =
        await androidImplementation.requestExactAlarmsPermission();

    debugPrint(
      'Permissions granted -> Notifications: $notificationsGranted, ExactAlarms: $exactAlarmsGranted',
    );

    return {
      'notifications': notificationsGranted ?? false,
      'exactAlarms': exactAlarmsGranted ?? false,
    };
  }

  /// Schedules an exact daily alarm based on the medication's scheduled time string.
  /// 
  /// Repeats daily at the exact time (`DateTimeComponents.time`) and uses
  /// `AndroidScheduleMode.exactAllowWhileIdle` so alarms ring even in battery saving / doze modes.
  Future<void> scheduleMedicationAlarm(Medication med) async {
    // Ensure service is initialized
    await initialize();

    if (!isPlatformAvailable) {
      debugPrint('Local notifications platform not registered in current runtime.');
      return;
    }

    // Parse medication time (e.g., "08:00 AM", "2:30 PM", "14:30")
    final timeOfDay = _parseTimeString(med.scheduledTime);
    final scheduledDate = _nextInstanceOfTime(timeOfDay.hour, timeOfDay.minute);

    // Generate unique stable notification ID from medication id
    final int notificationId = med.id.hashCode.abs() % 2147483647;

    // Query active notification mode ('sound' vs 'vibrate_only')
    String mode = 'sound';
    try {
      mode = await DatabaseHelper.instance.getNotificationMode();
    } catch (_) {}

    final bool isDiscreet = mode == 'vibrate_only';
    final targetChannel = isDiscreet ? _discreetChannel : _alarmChannel;

    // High-contrast, high-priority alarm notification details
    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      targetChannel.id,
      targetChannel.name,
      channelDescription: targetChannel.description,
      importance: isDiscreet ? Importance.high : Importance.max,
      priority: Priority.high,
      playSound: !isDiscreet,
      enableVibration: true,
      vibrationPattern: isDiscreet ? _discreetChannel.vibrationPattern : null,
      fullScreenIntent: true,
      visibility: NotificationVisibility.public,
      actions: <AndroidNotificationAction>[
        const AndroidNotificationAction(
          'action_taken',
          'TAKEN',
          showsUserInterface: false,
          cancelNotification: true,
        ),
        const AndroidNotificationAction(
          'action_snooze',
          'SNOOZE (10m)',
          showsUserInterface: false,
          cancelNotification: true,
        ),
        const AndroidNotificationAction(
          'action_skip',
          'SKIP',
          showsUserInterface: false,
          cancelNotification: true,
        ),
      ],
      category: isDiscreet ? AndroidNotificationCategory.reminder : AndroidNotificationCategory.alarm,
      audioAttributesUsage: isDiscreet ? AudioAttributesUsage.notification : AudioAttributesUsage.alarm,
      color: med.isHighRisk ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
      styleInformation: BigTextStyleInformation(
        med.isHighRisk
            ? '⚠️ HIGH-RISK MEDICATION • DOSE LIMIT WARNING\n${med.overdoseWarning}\n\nPrescribed: ${med.dosage}\nInstructions: ${med.instructions}'
            : 'Dosage: ${med.dosage}\nInstructions: ${med.instructions}',
        contentTitle: med.isHighRisk
            ? '⚠️ OVERDOSE WARNING: Time for ${med.name}'
            : '⏰ Time for ${med.name}',
        summaryText: med.scheduledTime,
      ),
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    final String notificationTitle = med.isHighRisk
        ? '⚠️ OVERDOSE ALERT: ${med.name}'
        : '⏰ Medication Reminder: ${med.name}';

    final String notificationBody = med.isHighRisk
        ? '${med.dosage} - STRICT OVERDOSE LIMIT. Check instructions.'
        : '${med.dosage} - ${med.instructions}';

    try {
      await _notificationsPlugin.zonedSchedule(
        id: notificationId,
        title: notificationTitle,
        body: notificationBody,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time, // Schedules daily recurring alarm
        payload: med.id,
      );

      debugPrint(
        'Successfully scheduled exact daily alarm for ${med.name} at ${timeOfDay.hour}:${timeOfDay.minute} (Next: $scheduledDate)',
      );
    } catch (e) {
      debugPrint('Error scheduling exact alarm for ${med.name}: $e');
    }
  }

  /// Handles interactive action buttons directly from the notification tray (Taken, Snooze, Skip)
  Future<void> _handleNotificationAction(String medicationId, String actionId) async {
    try {
      final med = await DatabaseHelper.instance.getMedicationById(medicationId);
      if (med == null) return;

      final now = DateTime.now().millisecondsSinceEpoch;

      if (actionId == 'action_taken') {
        // Mark as taken in SQLite
        await DatabaseHelper.instance.updateMedication(med.copyWith(isTaken: true));
        // Log adherence
        await DatabaseHelper.instance.insertAdherenceLog(
          AdherenceLog(
            medicationId: med.id,
            medicationName: med.name,
            action: 'taken',
            timestamp: now,
            scheduledTime: med.scheduledTime,
          ),
        );
      } else if (actionId == 'action_snooze') {
        // Snooze by 10 minutes
        await snoozeMedication(med, minutes: 10);
        await DatabaseHelper.instance.insertAdherenceLog(
          AdherenceLog(
            medicationId: med.id,
            medicationName: med.name,
            action: 'snoozed',
            timestamp: now,
            scheduledTime: med.scheduledTime,
          ),
        );
      } else if (actionId == 'action_skip') {
        // Cancel notification and log skip
        await cancelMedicationAlarm(med.id);
        await DatabaseHelper.instance.insertAdherenceLog(
          AdherenceLog(
            medicationId: med.id,
            medicationName: med.name,
            action: 'skipped',
            timestamp: now,
            scheduledTime: med.scheduledTime,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error handling notification action: $e');
    }
  }

  /// Snoozes a medication notification by a given number of minutes (defaults to 10 minutes).
  Future<void> snoozeMedication(Medication med, {int minutes = 10}) async {
    await initialize();
    if (!isPlatformAvailable) return;

    final tz.TZDateTime snoozeTime = tz.TZDateTime.now(tz.local).add(Duration(minutes: minutes));
    final int notificationId = (med.id.hashCode.abs() + 1000) % 2147483647;

    String mode = 'sound';
    try {
      mode = await DatabaseHelper.instance.getNotificationMode();
    } catch (_) {}

    final bool isDiscreet = mode == 'vibrate_only';
    final targetChannel = isDiscreet ? _discreetChannel : _alarmChannel;

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      targetChannel.id,
      targetChannel.name,
      channelDescription: targetChannel.description,
      importance: isDiscreet ? Importance.high : Importance.max,
      priority: Priority.high,
      playSound: !isDiscreet,
      enableVibration: true,
      vibrationPattern: isDiscreet ? _discreetChannel.vibrationPattern : null,
      fullScreenIntent: true,
      visibility: NotificationVisibility.public,
      actions: <AndroidNotificationAction>[
        const AndroidNotificationAction('action_taken', 'TAKEN', showsUserInterface: false, cancelNotification: true),
        const AndroidNotificationAction('action_snooze', 'SNOOZE (10m)', showsUserInterface: false, cancelNotification: true),
        const AndroidNotificationAction('action_skip', 'SKIP', showsUserInterface: false, cancelNotification: true),
      ],
    );

    await _notificationsPlugin.zonedSchedule(
      id: notificationId,
      title: '⏰ Snoozed Reminder: ${med.name}',
      body: 'Time for ${med.dosage}. Tap to open or choose an action.',
      scheduledDate: snoozeTime,
      notificationDetails: NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: med.id,
    );
  }

  /// Triggers an immediate test notification to confirm device audio, vibration, and notification permissions
  Future<void> showTestNotification() async {
    await initialize();
    if (!isPlatformAvailable) return;

    String mode = 'sound';
    try {
      mode = await DatabaseHelper.instance.getNotificationMode();
    } catch (_) {}

    final bool isDiscreet = mode == 'vibrate_only';
    final targetChannel = isDiscreet ? _discreetChannel : _alarmChannel;

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      targetChannel.id,
      targetChannel.name,
      channelDescription: targetChannel.description,
      importance: isDiscreet ? Importance.high : Importance.max,
      priority: Priority.high,
      playSound: !isDiscreet,
      enableVibration: true,
      vibrationPattern: isDiscreet ? _discreetChannel.vibrationPattern : null,
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.show(
      id: 999999,
      title: isDiscreet ? '📳 MedRemind Silent & Vibrate Alert' : '🔔 MedRemind Sound Alert',
      body: isDiscreet
          ? 'Silent mode active. Repeating vibration pulses triggered without noise.'
          : 'Normal mode active. Audio chime and vibration working properly!',
      notificationDetails: notificationDetails,
    );
  }

  /// Cancels an existing medication alarm by its ID.
  Future<void> cancelMedicationAlarm(String medicationId) async {
    if (!isPlatformAvailable) return;
    final int notificationId = medicationId.hashCode.abs() % 2147483647;
    try {
      await _notificationsPlugin.cancel(id: notificationId);
    } catch (e) {
      debugPrint('Error canceling alarm: $e');
    }
  }

  /// Cancels all scheduled alarms.
  Future<void> cancelAllAlarms() async {
    if (!isPlatformAvailable) return;
    try {
      await _notificationsPlugin.cancelAll();
    } catch (e) {
      debugPrint('Error canceling all alarms: $e');
    }
  }

  /// Helper to calculate the next occurrence of the specified hour and minute.
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // If time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  /// Parses diverse time string formats (e.g., "08:00 AM", "8:30 PM", "14:00") into [TimeOfDay].
  TimeOfDay _parseTimeString(String timeStr) {
    try {
      final clean = timeStr.trim().toUpperCase();
      final isPM = clean.contains('PM');
      final isAM = clean.contains('AM');

      // Strip letters and keep digits & colon
      final digitsAndColon = clean.replaceAll(RegExp(r'[^0-9:]'), '');
      final parts = digitsAndColon.split(':');

      int hour = int.parse(parts[0]);
      int minute = parts.length > 1 ? int.parse(parts[1]) : 0;

      if (isPM && hour < 12) {
        hour += 12;
      } else if (isAM && hour == 12) {
        hour = 0;
      }

      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      // Default fallback to 8:00 AM if parsing fails
      return const TimeOfDay(hour: 8, minute: 0);
    }
  }
}
