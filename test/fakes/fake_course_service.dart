import 'dart:async';

import 'package:studyflow/models/course.dart';
import 'package:studyflow/services/course_service.dart';

class FakeCourseService implements CourseService {
  final controller = StreamController<List<Course>>.broadcast(sync: true);

  @override
  Stream<List<Course>> watchCourses(String uid) => controller.stream;

  @override
  Future<bool> addCourse(String uid, Course course) async => true;

  @override
  Future<bool> updateCourse(Course course) async => true;

  @override
  Future<bool> deleteCourse(String uid, String courseId) async => true;
}
