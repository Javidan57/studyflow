import 'package:flutter_test/flutter_test.dart';
import 'package:studyflow/models/task.dart';
import 'package:studyflow/utils/reminder_time.dart';

void main() {
  final now = DateTime(2027, 1, 4, 12);

  Task taskDue(DateTime due, {bool isDone = false, bool remind = true}) {
    return Task(
      id: '1',
      title: 'Homework',
      courseId: 'c1',
      dueDate: due,
      isDone: isDone,
      remindDayBefore: remind,
    );
  }

  group('ReminderTime', () {
    test('is 09:00 on the day before the deadline', () {
      final task = taskDue(DateTime(2027, 2, 1, 23, 59));

      expect(ReminderTime.forTask(task, now), DateTime(2027, 1, 31, 9));
    });

    test('is empty for finished tasks, switched off and past reminders', () {
      final due = DateTime(2027, 1, 10);

      expect(ReminderTime.forTask(taskDue(due, isDone: true), now), isNull);
      expect(ReminderTime.forTask(taskDue(due, remind: false), now), isNull);
      expect(
        ReminderTime.forTask(taskDue(DateTime(2027, 1, 5)), now),
        isNull,
      );
    });
  });
}
