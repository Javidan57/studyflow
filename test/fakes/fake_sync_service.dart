import 'dart:async';

import 'package:studyflow/services/sync_service.dart';

class FakeSyncService implements SyncService {
  final controller = StreamController<bool>.broadcast(sync: true);
  DateTime? savedTime;

  @override
  Stream<bool> watchIsFromCache(String uid) => controller.stream;

  @override
  Future<void> saveLastSync(String uid, DateTime time) async {
    savedTime = time;
  }

  @override
  Future<DateTime?> readLastSync(String uid) async => savedTime;
}
