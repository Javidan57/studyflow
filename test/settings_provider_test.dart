import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyflow/providers/settings_provider.dart';
import 'package:studyflow/services/settings_service.dart';

void main() {
  group('SettingsProvider', () {
    test('restores the saved focus length after a restart', () async {
      SharedPreferences.setMockInitialValues({'focus_minutes': 40});
      final settings = SettingsProvider(SettingsService());

      await settings.load();

      expect(settings.focusMinutes, 40);
    });

    test('uses default values when saved data is invalid', () async {
      SharedPreferences.setMockInitialValues({
        'focus_minutes': 999,
        'short_break_minutes': 'abc',
      });
      final settings = SettingsProvider(SettingsService());

      await settings.load();

      expect(settings.focusMinutes, 25);
      expect(settings.shortBreakMinutes, 5);
    });

    test('remembers the last selected tab', () async {
      SharedPreferences.setMockInitialValues({});
      SettingsProvider(SettingsService()).setLastTab(3);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final reopened = SettingsProvider(SettingsService());
      await reopened.load();

      expect(reopened.lastTab, 3);
    });

    test('opens Home when the saved tab does not exist', () async {
      SharedPreferences.setMockInitialValues({'last_tab': 9});
      final settings = SettingsProvider(SettingsService());

      await settings.load();

      expect(settings.lastTab, 0);
    });
  });
}
