import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider(this._service);

  final TaskService _service;
  StreamSubscription<List<Task>>? _subscription;
  String? _uid;
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Task> get pending => _tasks.where((task) => !task.isDone).toList();

  void updateUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _listen();
  }

  void retry() {
    _listen();
    notifyListeners();
  }

  void _listen() {
    _subscription?.cancel();
    _tasks = [];
    _error = null;
    final uid = _uid;
    if (uid == null) {
      _isLoading = false;
      return;
    }
    _isLoading = true;
    _subscription = _service.watchTasks(uid).listen(
      (tasks) {
        tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        _tasks = tasks;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _error = 'Could not load your tasks. Check your connection.';
        notifyListeners();
      },
    );
  }

  Task? findById(String id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  List<Task> forCourse(String courseId) {
    return _tasks.where((task) => task.courseId == courseId).toList();
  }

  int pendingForCourse(String courseId) {
    return _tasks
        .where((task) => task.courseId == courseId && !task.isDone)
        .length;
  }

  Future<void> addTask(Task task) {
    final uid = _uid;
    if (uid == null) throw StateError('No signed-in user');
    return _service.addTask(uid, task);
  }

  Future<void> updateTask(Task task) => _service.updateTask(task);

  Future<void> setDone(Task task, bool isDone) {
    return _service.setDone(task.id, isDone);
  }

  Future<void> deleteTask(Task task) => _service.deleteTask(task.id);

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
