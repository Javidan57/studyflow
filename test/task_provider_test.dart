import 'package:flutter_test/flutter_test.dart';
import 'package:studyflow/models/task.dart';
import 'package:studyflow/providers/task_provider.dart';

import 'fakes/fake_task_service.dart';

Task makeTask(String id, DateTime dueDate, {bool isDone = false}) {
  return Task(
    id: id,
    title: 'Task $id',
    courseId: 'course1',
    dueDate: dueDate,
    isDone: isDone,
  );
}

void main() {
  group('TaskProvider', () {
    late FakeTaskService service;
    late TaskProvider provider;

    setUp(() {
      service = FakeTaskService();
      provider = TaskProvider(service);
      provider.updateUser('user1');
    });

    test('sorts tasks by due date and finds pending ones', () {
      service.controller.add([
        makeTask('late', DateTime(2027, 1, 20)),
        makeTask('done', DateTime(2027, 1, 10), isDone: true),
        makeTask('early', DateTime(2027, 1, 5)),
      ]);

      expect(provider.isLoading, false);
      expect(provider.tasks.first.id, 'early');
      expect(provider.pending.length, 2);
    });

    test('clears the old tasks when another user logs in', () {
      service.controller.add([makeTask('a', DateTime(2027, 1, 5))]);

      provider.updateUser('user2');

      expect(provider.tasks, isEmpty);
    });
  });
}
