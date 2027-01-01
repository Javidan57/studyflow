import '../models/task.dart';

class ReminderTime {
  static const int hour = 9;

  // 09:00 on the day before the deadline, or null if no reminder is needed.
  static DateTime? forTask(Task task, DateTime now) {
    if (task.isDone || !task.remindDayBefore) return null;
    final due = task.dueDate;
    final time = DateTime(due.year, due.month, due.day - 1, hour);
    return time.isAfter(now) ? time : null;
  }
}
