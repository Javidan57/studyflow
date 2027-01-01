import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/task.dart';
import '../utils/reminder_time.dart';

class NotificationService {
  static const int _timerId = 1;
  static const int _firstTaskId = 100;
  static const int _maxTaskReminders = 50;
  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'study_reminders',
      'Study reminders',
      channelDescription: 'Deadlines and finished focus sessions',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<void> _queue = Future<void>.value();

  Future<void> init() {
    return _run(() async {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
    });
  }

  Future<void> requestPermission() {
    return _run(() async {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    });
  }

  Future<void> scheduleTaskReminders(List<Task> tasks) {
    return _run(() async {
      final waiting = await _plugin.pendingNotificationRequests();
      for (final request in waiting) {
        if (request.id >= _firstTaskId) await _plugin.cancel(id: request.id);
      }
      var id = _firstTaskId;
      for (final task in tasks) {
        final time = ReminderTime.forTask(task, DateTime.now());
        if (time == null) continue;
        if (id >= _firstTaskId + _maxTaskReminders) break;
        await _schedule(id, 'Due tomorrow', task.title, time);
        id++;
      }
    });
  }

  Future<void> scheduleTimerEnd(DateTime time, String mode) {
    return _run(() => _schedule(_timerId, '$mode finished', _timerText, time));
  }

  Future<void> showTimerEnd(String mode) {
    return _run(() async {
      await _plugin.cancel(id: _timerId);
      await _plugin.show(
        id: _timerId,
        title: '$mode finished',
        body: _timerText,
        notificationDetails: _details,
      );
    });
  }

  Future<void> cancelTimerEnd() => _run(() => _plugin.cancel(id: _timerId));

  static const String _timerText = 'Open StudyFlow to continue.';

  Future<void> _schedule(int id, String title, String body, DateTime time) {
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(time, tz.UTC),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // Runs one request at a time. A failed notification must not stop the app.
  Future<void> _run(Future<void> Function() action) {
    return _queue = _queue.then((_) => action()).catchError((_) {});
  }
}
