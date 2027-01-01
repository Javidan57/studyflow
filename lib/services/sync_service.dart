import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SyncService {
  static void enableOfflineCache() {
    FirebaseFirestore.instance.settings =
        const Settings(persistenceEnabled: true);
  }

  // True while Firestore shows data saved on the device instead of the server.
  Stream<bool> watchIsFromCache(String uid) {
    return FirebaseFirestore.instance
        .collection('courses')
        .where('createdBy', isEqualTo: uid)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) => snapshot.metadata.isFromCache);
  }

  Future<void> saveLastSync(String uid, DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_sync_$uid', time.toIso8601String());
  }

  Future<DateTime?> readLastSync(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.get('last_sync_$uid');
    return saved is String ? DateTime.tryParse(saved) : null;
  }
}
