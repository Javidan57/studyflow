import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/course.dart';
import 'save_helper.dart';

class CourseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _courses =>
      _db.collection('courses');

  Stream<List<Course>> watchCourses(String uid) {
    return _courses
        .where('createdBy', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      final courses = snapshot.docs
          .map((doc) => Course.fromMap(doc.data(), doc.id))
          .toList();
      courses.sort((a, b) => a.code.compareTo(b.code));
      return courses;
    });
  }

  Future<bool> addCourse(String uid, Course course) {
    return SaveHelper.confirmed(
      _courses.add({
        ...course.toMap(),
        'createdBy': uid,
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  Future<bool> updateCourse(Course course) {
    return SaveHelper.confirmed(
      _courses.doc(course.id).update(course.toMap()),
    );
  }

  Future<bool> deleteCourse(String uid, String courseId) async {
    final tasks = await _db
        .collection('tasks')
        .where('createdBy', isEqualTo: uid)
        .where('courseId', isEqualTo: courseId)
        .get();
    final batch = _db.batch();
    for (final doc in tasks.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_courses.doc(courseId));
    return SaveHelper.confirmed(batch.commit());
  }
}
