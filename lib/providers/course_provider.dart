import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../services/course_service.dart';

class CourseProvider extends ChangeNotifier {
  CourseProvider(this._service);

  final CourseService _service;
  StreamSubscription<List<Course>>? _subscription;
  String? _uid;
  List<Course> _courses = [];
  bool _isLoading = false;
  String? _error;

  List<Course> get courses => _courses;
  bool get isLoading => _isLoading;
  String? get error => _error;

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
    _courses = [];
    _error = null;
    final uid = _uid;
    if (uid == null) {
      _isLoading = false;
      return;
    }
    _isLoading = true;
    _subscription = _service.watchCourses(uid).listen(
      (courses) {
        _courses = courses;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _error = 'Could not load your courses. Check your connection.';
        notifyListeners();
      },
    );
  }

  Course? findById(String? id) {
    for (final course in _courses) {
      if (course.id == id) return course;
    }
    return null;
  }

  bool codeExists(String code, {String? exceptId}) {
    return _courses.any(
      (course) => course.code == code && course.id != exceptId,
    );
  }

  Future<void> addCourse(Course course) {
    return _service.addCourse(_requireUid(), course);
  }

  Future<void> updateCourse(Course course) {
    return _service.updateCourse(course);
  }

  Future<void> deleteCourse(Course course) {
    return _service.deleteCourse(_requireUid(), course.id);
  }

  String _requireUid() {
    final uid = _uid;
    if (uid == null) throw StateError('No signed-in user');
    return uid;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
