import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyflow/providers/sync_provider.dart';
import 'package:studyflow/services/sync_service.dart';

import 'fakes/fake_sync_service.dart';

void main() {
  const shortDelay = Duration(milliseconds: 5);
  const wait = Duration(milliseconds: 50);

  group('SyncProvider', () {
    test('goes offline on cached data and back online on server data',
        () async {
      final service = FakeSyncService();
      final sync = SyncProvider(service, delay: shortDelay);
      sync.updateUser('user1');

      service.controller.add(true);
      await Future<void>.delayed(wait);
      expect(sync.isOffline, true);

      service.controller.add(false);
      expect(sync.isOffline, false);
      expect(service.savedTime, isNotNull);
    });
  });

  group('SyncService', () {
    test('keeps the last update time separate for each user', () async {
      SharedPreferences.setMockInitialValues({});
      final service = SyncService();
      final time = DateTime(2027, 1, 3, 14, 30);

      await service.saveLastSync('user1', time);

      expect(await service.readLastSync('user1'), time);
      expect(await service.readLastSync('user2'), isNull);
    });

    test('ignores a broken saved time', () async {
      SharedPreferences.setMockInitialValues({'last_sync_user1': 'broken'});

      expect(await SyncService().readLastSync('user1'), isNull);
    });
  });
}
