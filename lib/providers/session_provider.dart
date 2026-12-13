import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/study_session.dart';
import '../services/session_service.dart';
import '../utils/date_formatter.dart';

class SessionProvider extends ChangeNotifier {
  SessionProvider(this._service);

  final SessionService _service;
  StreamSubscription<List<StudySession>>? _subscription;
  String? _uid;
  List<StudySession> _sessions = [];
  bool _isLoading = false;
  String? _error;

  List<StudySession> get sessions => _sessions;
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
    _sessions = [];
    _error = null;
    final uid = _uid;
    if (uid == null) {
      _isLoading = false;
      return;
    }
    _isLoading = true;
    _subscription = _service.watchSessions(uid).listen(
      (sessions) {
        _sessions = sessions;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _error = 'Could not load your study history. Check your connection.';
        notifyListeners();
      },
    );
  }

  int minutesOn(DateTime day) {
    final target = DateFormatter.dayOnly(day);
    return _sessions
        .where((session) => DateFormatter.dayOnly(session.date) == target)
        .fold<int>(0, (sum, session) => sum + session.minutes);
  }

  List<StudySession> forCourse(String courseId) {
    return _sessions.where((session) => session.courseId == courseId).toList();
  }

  int minutesForCourse(String courseId) {
    return forCourse(courseId)
        .fold<int>(0, (sum, session) => sum + session.minutes);
  }

  List<StudySession> forTask(String taskId) {
    return _sessions.where((session) => session.taskId == taskId).toList();
  }

  Future<void> addSession(StudySession session) {
    final uid = _uid;
    if (uid == null) throw StateError('No signed-in user');
    return _service.addSession(uid, session);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
