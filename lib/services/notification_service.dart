import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static const int morningNotificationId = 0;
  static const int eveningSmartNotificationId = 1;
  static const int comebackNotificationId = 2;
  static const int weeklySummaryNotificationId = 3;

  Future<void> init() async {
    tz.initializeTimeZones();
    
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
        
    const DarwinInitializationSettings initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true, requestBadgePermission: true, requestSoundPermission: true,
    );
    
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid, iOS: initializationSettingsIOS,
    );
    
    await _notificationsPlugin.initialize(initializationSettings);
    
    _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();

    // Default schedules
    _scheduleMorningReminder();
    _scheduleEveningSmartReminder();
    _scheduleWeeklySummaryReminder();
  }

  Future<void> _scheduleMorningReminder() async {
    await _notificationsPlugin.zonedSchedule(
      morningNotificationId,
      'Good Morning! ☀️',
      'Time for some progress! Check your Consista habits for today!',
      _getTime(9, 0),
      const NotificationDetails(
        android: AndroidNotificationDetails('morning_channel', 'Morning Reminders', importance: Importance.max, priority: Priority.high),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleEveningSmartReminder() async {
    await _notificationsPlugin.zonedSchedule(
      eveningSmartNotificationId,
      'Stay Consistent! 🌙',
      'You have pending habits. Don\'t break your streak!',
      _getTime(20, 0),
      const NotificationDetails(
        android: AndroidNotificationDetails('evening_channel', 'Evening Reminders', importance: Importance.max, priority: Priority.high),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleWeeklySummaryReminder() async {
    await _notificationsPlugin.zonedSchedule(
      weeklySummaryNotificationId,
      'Weekly Report Ready 📊',
      'It\'s Sunday! Tap here to view your weekly Consista summary.',
      _getUpcomingSunday(18, 0), // Sunday at 6 PM
      const NotificationDetails(
        android: AndroidNotificationDetails('weekly_channel', 'Weekly Summary', importance: Importance.defaultImportance),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  /// Triggers automatically on app load to reset the 48 hour comeback timer
  Future<void> updateComebackReminder() async {
    await _notificationsPlugin.cancel(comebackNotificationId);
    
    final scheduledDate = tz.TZDateTime.now(tz.local).add(const Duration(days: 2));
    await _notificationsPlugin.zonedSchedule(
      comebackNotificationId,
      'We Miss You! 🥺',
      'Your habits are waiting. Taking a break? Just 1 minute can save your streak.',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails('retention_channel', 'Inactivity Alerts', importance: Importance.high),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelEveningReminder() async {
    await _notificationsPlugin.cancel(eveningSmartNotificationId);
  }
  Future<void> restoreEveningReminder() async {
    await _scheduleEveningSmartReminder();
  }

  tz.TZDateTime _getTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) scheduledDate = scheduledDate.add(const Duration(days: 1));
    return scheduledDate;
  }

  tz.TZDateTime _getUpcomingSunday(int hour, int minute) {
    tz.TZDateTime scheduledDate = _getTime(hour, minute);
    while (scheduledDate.weekday != DateTime.sunday) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}