import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/special_day.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // Initialize notifications
  static Future<void> initialize() async {
    try {
      // Initialize timezone
      tz.initializeTimeZones();
      
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _notifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Request permissions (non-blocking)
      _requestPermissions();
    } catch (e) {
      print('Failed to initialize notifications: $e');
      // Don't rethrow - let app continue
    }
  }

  // Request notification permissions
  static Future<void> _requestPermissions() async {
    try {
      await _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
    } catch (e) {
      print('Failed to request notification permissions: $e');
      // Don't rethrow - let app continue
    }
  }

  // Check and request exact alarm permission
  static Future<bool> requestExactAlarmPermission() async {
    final androidImplementation = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidImplementation != null) {
      return await androidImplementation.requestExactAlarmsPermission() ?? false;
    }
    return false;
  }

  // Handle notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - you can navigate to specific screen
    print('Notification tapped: ${response.payload}');
  }

  // Schedule notification for special day
  static Future<void> scheduleSpecialDayNotification(SpecialDay specialDay) async {
    try {
      final daysUntil = specialDay.daysUntilNext;
      print('Scheduling notification for ${specialDay.title}: daysUntil = $daysUntil');
      
      // Don't schedule if it's more than 365 days away
      if (daysUntil > 365) {
        print('Skipping notification for ${specialDay.title}: too far in future');
        return;
      }

      // Request exact alarm permission if needed
      await requestExactAlarmPermission();

      // If it's today (daysUntil = 0), show immediate notification
      if (daysUntil == 0) {
        print('Showing immediate notification for today: ${specialDay.title}');
        await showImmediateNotification(
          title: 'Today: ${specialDay.title}',
          body: 'It\'s ${specialDay.personName}\'s ${specialDay.title} today!',
          payload: specialDay.id,
        );
        return;
      }

      // Schedule reminder 1 day before
      if (daysUntil > 1) {
        final reminderDate = specialDay.nextOccurrence.subtract(const Duration(days: 1));
        await _scheduleNotification(
          id: specialDay.id.hashCode,
          title: 'Reminder: ${specialDay.title}',
          body: '${specialDay.personName}\'s ${specialDay.title} is tomorrow!',
          scheduledDate: reminderDate,
          payload: specialDay.id,
        );
      }

      // Schedule notification on the day (for future dates)
      if (daysUntil > 0) {
        await _scheduleNotification(
          id: specialDay.id.hashCode + 1,
          title: 'Today: ${specialDay.title}',
          body: 'It\'s ${specialDay.personName}\'s ${specialDay.title} today!',
          scheduledDate: specialDay.nextOccurrence,
          payload: specialDay.id,
        );
      }
    } catch (e) {
      print('Error scheduling notification: $e');
      // Continue without crashing the app
    }
  }

  // Schedule a notification
  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'special_day_reminders',
          'Special Day Reminders',
          channelDescription: 'Notifications for special days and reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Cancel notification
  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // Cancel all notifications for a special day
  static Future<void> cancelSpecialDayNotifications(SpecialDay specialDay) async {
    await cancelNotification(specialDay.id.hashCode);
    await cancelNotification(specialDay.id.hashCode + 1);
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Get pending notifications
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  // Show immediate notification (for testing)
  static Future<void> showImmediateNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'special_day_reminders',
          'Special Day Reminders',
          channelDescription: 'Notifications for special days and reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }

  // Schedule a notification (for testing)
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    await _scheduleNotification(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      payload: payload,
    );
  }
}
