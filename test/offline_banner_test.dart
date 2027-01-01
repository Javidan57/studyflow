import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:studyflow/providers/sync_provider.dart';
import 'package:studyflow/widgets/offline_banner.dart';

import 'fakes/fake_sync_service.dart';

void main() {
  testWidgets('Offline banner appears offline and hides when back online',
      (tester) async {
    final service = FakeSyncService();
    final sync = SyncProvider(service);
    sync.updateUser('user1');

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: sync,
        child: const MaterialApp(home: Scaffold(body: OfflineBanner())),
      ),
    );
    expect(find.textContaining('Showing saved data'), findsNothing);

    service.controller.add(true);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(find.textContaining('Showing saved data'), findsOneWidget);

    service.controller.add(false);
    await tester.pump();
    expect(find.textContaining('Showing saved data'), findsNothing);
  });
}
