import 'dart:async';

import 'package:studyflow/models/task.dart';
import 'package:studyflow/services/task_service.dart';

class FakeTaskService implements TaskService {
  final controller = StreamController<List<Task>>.broadcast(sync: true);

  @override
  Stream<List<Task>> watchTasks(String uid) => controller.stream;

  @override
  Future<bool> addTask(String uid, Task task) async => true;

  @override
  Future<bool> updateTask(Task task) async => true;

  @override
  Future<bool> setDone(String taskId, bool isDone) async => true;

  @override
  Future<bool> deleteTask(String taskId) async => true;
}
