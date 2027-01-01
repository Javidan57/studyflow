import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/study_session.dart';
import 'save_helper.dart';

class SessionService {
  final CollectionReference<Map<String, dynamic>> _sessions =
      FirebaseFirestore.instance.collection('sessions');

  Stream<List<StudySession>> watchSessions(String uid) {
    return _sessions
        .where('createdBy', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      final sessions = snapshot.docs
          .map((doc) => StudySession.fromMap(doc.data(), doc.id))
          .toList();
      sessions.sort((a, b) => b.date.compareTo(a.date));
      return sessions;
    });
  }

  Future<bool> addSession(String uid, StudySession session) {
    return SaveHelper.confirmed(
      _sessions.add({
        ...session.toMap(),
        'createdBy': uid,
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }
}
