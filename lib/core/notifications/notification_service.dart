import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../config/theme/app_colors.dart';
import '../monitoring/app_monitor.dart';

export 'package:flutter_local_notifications/flutter_local_notifications.dart'
    show DateTimeComponents;

/// Emitted whenever a user taps a notification or one of its lock-screen
/// action buttons (`mark_done`, `snooze_15m`, `log_payment`).
@immutable
class NotificationActionEvent {
  final String? actionId;
  final String? payload;

  const NotificationActionEvent({this.actionId, this.payload});

  /// Target tab index inferred from payload prefix (`planner:...`, `money:...`, etc.).
  int? get targetTabIndex {
    final p = payload?.toLowerCase() ?? '';
    if (p.startsWith('planner:') || p.startsWith('countdown:')) return 1;
    if (p.startsWith('money:') || p.startsWith('sub:')) return 2;
    if (p.startsWith('note:')) return 3;
    if (p.startsWith('vault:')) return 4;
    if (p.startsWith('today:') || p.startsWith('habit:')) return 0;
    return null;
  }
}

class NotificationActionIds {
  static const String markDone = 'mark_done';
  static const String snooze15m = 'snooze_15m';
  static const String logPayment = 'log_payment';
}

abstract class NotificationService {
  Future<void> initialize();
  Future<bool> requestPermissions();
  Stream<NotificationActionEvent> get actionStream;
  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String channelId = NotificationChannels.reminders,
  });
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    String channelId = NotificationChannels.reminders,
    DateTimeComponents? matchDateTimeComponents,
  });
  Future<void> showOngoingFocusNotification({
    required String title,
    required String remainingLabel,
  });
  Future<void> cancelOngoingFocusNotification();
  Future<void> cancelNotification(int id);
  Future<void> cancelAllNotifications();
}

class NotificationChannels {
  static const String reminders = 'daily_life_reminders';
  static const String countdowns = 'daily_life_countdowns';
  static const String focus = 'daily_life_focus';
  static const int ongoingFocusId = 999001;
}

class NotificationServiceImpl implements NotificationService {
  final FlutterLocalNotificationsPlugin _plugin;
  final StreamController<NotificationActionEvent> _actionController =
      StreamController<NotificationActionEvent>.broadcast();
  bool _isInitialized = false;

  NotificationServiceImpl({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  @override
  Stream<NotificationActionEvent> get actionStream => _actionController.stream;

  @override
  Future<void> initialize() async {
    if (_isInitialized || kIsWeb) return;

    try {
      tz.initializeTimeZones();

      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );

      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          AppMonitor.instance.recordBreadcrumb(
            category: 'notifications.tap',
            message: 'Notification response (${response.actionId ?? "open"})',
          );
          if (!_actionController.isClosed) {
            _actionController.add(
              NotificationActionEvent(
                actionId: response.actionId,
                payload: response.payload,
              ),
            );
          }
        },
      );

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidImplementation = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

        if (androidImplementation != null) {
          await androidImplementation.createNotificationChannel(
            const AndroidNotificationChannel(
              NotificationChannels.reminders,
              'Daily Life Reminders',
              description:
                  'Notifications for smart reminders and planner tasks',
              importance: Importance.max,
              enableVibration: true,
              playSound: true,
            ),
          );
          await androidImplementation.createNotificationChannel(
            const AndroidNotificationChannel(
              NotificationChannels.countdowns,
              'Important Countdowns',
              description:
                  'Advance alerts and countdown milestone notifications',
              importance: Importance.high,
              enableVibration: true,
              playSound: true,
            ),
          );
          await androidImplementation.createNotificationChannel(
            const AndroidNotificationChannel(
              NotificationChannels.focus,
              'Pomodoro Focus Alerts',
              description: 'Alerts when Pomodoro focus sprint or breaks end',
              importance: Importance.high,
              enableVibration: true,
              playSound: true,
            ),
          );
        }
      }

      _isInitialized = true;
    } catch (e, st) {
      AppMonitor.instance.recordError(
        e,
        st,
        source: 'notifications.initialize',
      );
    }
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      if (kIsWeb) return false;
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        if (androidImpl != null) {
          return (await androidImpl.requestNotificationsPermission()) ?? false;
        }
      } else if (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS) {
        final darwinImpl = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        if (darwinImpl != null) {
          return (await darwinImpl.requestPermissions(
                alert: true,
                badge: true,
                sound: true,
              )) ??
              false;
        }
      }
    } catch (e, st) {
      AppMonitor.instance.recordError(
        e,
        st,
        source: 'notifications.permissions',
      );
    }
    return false;
  }

  @override
  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String channelId = NotificationChannels.reminders,
  }) async {
    try {
      final details = _getNotificationDetails(
        channelId: channelId,
        includeReminderActions: channelId == NotificationChannels.reminders,
      );
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
        payload: payload,
      );
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'notifications.show');
    }
  }

  @override
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    String channelId = NotificationChannels.reminders,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    try {
      final now = DateTime.now();
      if (scheduledDate.isBefore(now) && matchDateTimeComponents == null) {
        await showInstantNotification(
          id: id,
          title: title,
          body: body,
          payload: payload,
          channelId: channelId,
        );
        return;
      }

      final details = _getNotificationDetails(
        channelId: channelId,
        includeReminderActions: channelId == NotificationChannels.reminders,
      );
      final tzDateTime = tz.TZDateTime.from(scheduledDate, tz.local);

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzDateTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'notifications.schedule');
      await showInstantNotification(
        id: id,
        title: title,
        body: body,
        payload: payload,
        channelId: channelId,
      );
    }
  }

  @override
  Future<void> showOngoingFocusNotification({
    required String title,
    required String remainingLabel,
  }) async {
    if (kIsWeb) return;
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          NotificationChannels.focus,
          'Pomodoro Focus Alerts',
          channelDescription: 'Live focus sprint progress',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          color: AppColors.focusPomodoro,
        ),
        iOS: DarwinNotificationDetails(presentSound: false),
      );
      await _plugin.show(
        id: NotificationChannels.ongoingFocusId,
        title: title,
        body: '$remainingLabel remaining',
        notificationDetails: details,
        payload: 'planner:focus',
      );
    } catch (e, st) {
      AppMonitor.instance.recordError(
        e,
        st,
        source: 'notifications.focus_ongoing',
      );
    }
  }

  @override
  Future<void> cancelOngoingFocusNotification() =>
      cancelNotification(NotificationChannels.ongoingFocusId);

  @override
  Future<void> cancelNotification(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'notifications.cancel');
    }
  }

  @override
  Future<void> cancelAllNotifications() async {
    try {
      await _plugin.cancelAll();
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'notifications.cancelAll');
    }
  }

  NotificationDetails _getNotificationDetails({
    required String channelId,
    bool includeReminderActions = false,
  }) {
    String channelName;
    String channelDesc;

    switch (channelId) {
      case NotificationChannels.countdowns:
        channelName = 'Important Countdowns';
        channelDesc = 'Notifications for milestone events and countdowns';
        break;
      case NotificationChannels.focus:
        channelName = 'Pomodoro Focus Alerts';
        channelDesc = 'Alerts for Pomodoro timer and breaks';
        break;
      case NotificationChannels.reminders:
      default:
        channelName = 'Daily Life Reminders';
        channelDesc = 'Notifications for scheduled tasks and reminders';
        break;
    }

    final actions = includeReminderActions
        ? const <AndroidNotificationAction>[
            AndroidNotificationAction(
              NotificationActionIds.markDone,
              'Mark Done',
            ),
            AndroidNotificationAction(
              NotificationActionIds.snooze15m,
              'Snooze +15m',
            ),
            AndroidNotificationAction(
              NotificationActionIds.logPayment,
              'Log Payment',
            ),
          ]
        : null;

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDesc,
      importance: Importance.max,
      priority: Priority.high,
      color: AppColors.moduleTime,
      ledColor: AppColors.moduleTime,
      ledOnMs: 1000,
      ledOffMs: 500,
      showWhen: true,
      category: AndroidNotificationCategory.reminder,
      actions: actions,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    return NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );
  }
}
