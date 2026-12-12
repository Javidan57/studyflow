import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_constants.dart';
import '../utils/parsing.dart';

class Task {
  Task({
    required this.id,
    required this.title,
    required this.courseId,
    required this.dueDate,
    this.priority = 'Medium',
    this.notes = '',
    this.isDone = false,
    this.remindDayBefore = true,
    this.createdBy = '',
    this.createdAt,
  });

  final String id;
  final String title;
  final String courseId;
  final DateTime dueDate;
  final String priority;
  final String notes;
  final bool remindDayBefore;
  final String createdBy;
  final DateTime? createdAt;
  bool isDone;

  factory Task.fromMap(Map<String, dynamic> map, String id) {
    final priority = Parsing.string(map['priority'], 'Medium');
    return Task(
      id: id,
      title: Parsing.string(map['title'], 'Untitled task'),
      courseId: Parsing.string(map['courseId']),
      dueDate: Parsing.date(map['dueDate']) ?? DateTime.now(),
      priority:
          AppConstants.priorities.contains(priority) ? priority : 'Medium',
      notes: Parsing.string(map['notes']),
      isDone: Parsing.boolean(map['isDone']),
      remindDayBefore: Parsing.boolean(map['remindDayBefore'], true),
      createdBy: Parsing.string(map['createdBy']),
      createdAt: Parsing.date(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'courseId': courseId,
      'dueDate': Timestamp.fromDate(dueDate),
      'priority': priority,
      'notes': notes,
      'isDone': isDone,
      'remindDayBefore': remindDayBefore,
    };
  }
}
