import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:studyflow/services/save_helper.dart';

void main() {
  group('SaveHelper', () {
    test('returns true when the server confirms the change', () async {
      final result = await SaveHelper.confirmed(Future<void>.value());

      expect(result, true);
    });

    test('stops waiting when there is no connection', () async {
      final neverFinishes = Completer<void>().future;

      final result = await SaveHelper.confirmed(
        neverFinishes,
        limit: const Duration(milliseconds: 10),
      );

      expect(result, false);
    });
  });
}
