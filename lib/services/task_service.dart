import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task.dart';

class TaskService {
  final CollectionReference<Map<String, dynamic>> _tasks =
      FirebaseFirestore.instance.collection('tasks');

  Stream<List<Task>> watchTasks(String uid) {
    return _tasks
        .where('createdBy', isEqualTo: uid)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Task.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> addTask(String uid, Task task) {
    return _tasks.add({
      ...task.toMap(),
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTask(Task task) {
    return _tasks.doc(task.id).update(task.toMap());
  }

  Future<void> setDone(String taskId, bool isDone) {
    return _tasks.doc(taskId).update({'isDone': isDone});
  }

  Future<void> deleteTask(String taskId) {
    return _tasks.doc(taskId).delete();
  }
}
