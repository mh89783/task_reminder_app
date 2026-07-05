import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 初始化时区
    tz.initializeTimeZones();
    // 初始化 Android 设置
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    // 初始化 iOS 设置
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(settings);
  }

  // 请求通知权限
  Future<void> requestPermissions() async {
    // Android 13+ 需要 POST_NOTIFICATIONS 权限
    await Permission.notification.request();
  }

  // 调度一个通知
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    // 将 DateTime 转换为 TZDateTime
    final tz.TZDateTime scheduledTZ = tz.TZDateTime.from(scheduledTime, tz.local);

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'task_channel_id', // 频道ID
      '任务提醒', // 频道名称
      channelDescription: '用于提醒任务和习惯',
      importance: Importance.max,
      priority: Priority.high,
      // 设置为 true 可以让通知常驻，直到被取消
      ongoing: true,
    );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTZ,
      details,
      // 即使在低电量或勿扰模式下也精确触发
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // 取消特定通知
  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }

  // 取消所有通知
  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }
}