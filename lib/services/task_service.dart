import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task.dart';
import 'save_helper.dart';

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

  Future<bool> addTask(String uid, Task task) {
    return SaveHelper.confirmed(
      _tasks.add({
        ...task.toMap(),
        'createdBy': uid,
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  Future<bool> updateTask(Task task) {
    return SaveHelper.confirmed(_tasks.doc(task.id).update(task.toMap()));
  }

  Future<bool> setDone(String taskId, bool isDone) {
    return SaveHelper.confirmed(
      _tasks.doc(taskId).update({'isDone': isDone}),
    );
  }

  Future<bool> deleteTask(String taskId) {
    return SaveHelper.confirmed(_tasks.doc(taskId).delete());
  }
}
