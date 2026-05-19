import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

// ─── Platform Setup Notes ────────────────────────────────────────────────────
// Android — add to android/app/src/main/AndroidManifest.xml inside <manifest>:
//   <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
//   <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
//   <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
// Also add inside <application>:
//   <receiver android:exported="false"
//     android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
//   <receiver android:exported="false"
//     android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
//     <intent-filter>
//       <action android:name="android.intent.action.BOOT_COMPLETED"/>
//       <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
//     </intent-filter>
//   </receiver>
//
// iOS — permission is requested at runtime (handled in requestPermission below).
// ─────────────────────────────────────────────────────────────────────────────

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  static const int _billNotificationId = 1;
  static const String _prefEnabled = 'bill_notifications_enabled';
  static const String _channelId = 'powerpay_bill_channel';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Manila'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _plugin.initialize(settings);
  }

  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    bool granted = false;
    if (android != null) {
      granted = await android.requestNotificationsPermission() ?? false;
    } else if (ios != null) {
      granted = await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return granted;
  }

  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefEnabled) ?? true;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefEnabled, enabled);
    if (enabled) {
      await scheduleMonthlyBillNotification();
    } else {
      await _plugin.cancel(_billNotificationId);
    }
  }

  // Schedules a recurring notification on the 15th of every month at 9:00 AM PH time.
  Future<void> scheduleMonthlyBillNotification() async {
    await _plugin.cancel(_billNotificationId);

    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, 15, 9, 0);
    if (scheduled.isBefore(now)) {
      final next = now.month == 12
          ? tz.TZDateTime(tz.local, now.year + 1, 1, 15, 9, 0)
          : tz.TZDateTime(tz.local, now.year, now.month + 1, 15, 9, 0);
      scheduled = next;
    }

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      'Bill Notifications',
      channelDescription: 'Monthly electric bill availability alerts',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(''),
    );
    const iosDetails = DarwinNotificationDetails(badgeNumber: 1);
    const details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _plugin.zonedSchedule(
      _billNotificationId,
      '⚡ Your Electric Bill is Ready!',
      'Your monthly electric bill is now available. Tap to view your charges and pay.',
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      // Repeats on the same day-of-month and time every month
      matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime,
    );
  }

  // Shows an immediate notification — used for the "Send Test" button.
  Future<void> showTestNotification(String billAmount) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      'Bill Notifications',
      channelDescription: 'Monthly electric bill availability alerts',
      importance: Importance.max,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails(badgeNumber: 1);
    const details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _plugin.show(
      0,
      '⚡ Your Electric Bill is Ready!',
      'Your bill of $billAmount is now available. Due May 31, 2026.',
      details,
    );
  }
}
