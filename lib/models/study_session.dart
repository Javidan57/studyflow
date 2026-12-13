import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/parsing.dart';

class StudySession {
  StudySession({
    required this.id,
    required this.minutes,
    required this.date,
    this.courseId,
    this.taskId,
    this.taskTitle,
    this.createdBy = '',
    this.createdAt,
  });

  final String id;
  final int minutes;
  final DateTime date;
  final String? courseId;
  final String? taskId;
  final String? taskTitle;
  final String createdBy;
  final DateTime? createdAt;

  factory StudySession.fromMap(Map<String, dynamic> map, String id) {
    return StudySession(
      id: id,
      minutes: Parsing.integer(map['minutes']),
      date: Parsing.date(map['date']) ?? DateTime.now(),
      courseId: Parsing.optionalString(map['courseId']),
      taskId: Parsing.optionalString(map['taskId']),
      taskTitle: Parsing.optionalString(map['taskTitle']),
      createdBy: Parsing.string(map['createdBy']),
      createdAt: Parsing.date(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'minutes': minutes,
      'date': Timestamp.fromDate(date),
      'courseId': courseId,
      'taskId': taskId,
      'taskTitle': taskTitle,
    };
  }
}
