import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';
import '../task.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    tz.initializeTimeZones();

    final deviceTimeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(deviceTimeZone.identifier));

    await plugin.initialize(settings: settings);
  }

  static Future<bool> requestPermissions() async {
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (android == null) return false;

    final notificationsAllowed = await android.requestNotificationsPermission();

    if (notificationsAllowed != true) return false;

    final exactAlarmsAllowed = await android.requestExactAlarmsPermission();

    return exactAlarmsAllowed == true;
  }

  static Future<bool> scheduleTask(Task task) async {
    if (task.id == null) return false;

    try {
      // يلغي الموعد القديم عند تعديل المهمة
      await plugin.cancel(id: task.id!);

      // المهمة المكتملة لا تحتاج تنبيهًا
      if (task.isCompleted) return true;

      // لا نُجدول موعدًا مضى
      if (!task.reminderAt.isAfter(DateTime.now())) return true;

      bool allowed = await requestPermissions();
      if (!allowed) return false;

      await plugin.zonedSchedule(
        id: task.id!,
        title: 'موعد المهمة',
        body: task.title,
        scheduledDate: tz.TZDateTime.from(task.reminderAt, tz.local),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'tasks_channel',
            'تنبيهات المهام',
            channelDescription: 'تذكير بمواعيد المهام',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      return true;
    } catch (e) {
      debugPrint('تعذر جدولة التنبيه: $e');
      return false;
    }
  }

  static Future<void> cancelTask(Task task) async {
    if (task.id != null) {
      await plugin.cancel(id: task.id!);
    }
  }

}
