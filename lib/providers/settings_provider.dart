import 'package:flutter/foundation.dart';

import '../services/settings_service.dart';
import '../utils/app_constants.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._service);

  static const String _focusKey = 'focus_minutes';
  static const String _shortBreakKey = 'short_break_minutes';
  static const String _longBreakKey = 'long_break_minutes';
  static const String _remindersKey = 'deadline_reminders';
  static const String _alertsKey = 'timer_alerts';
  static const String _lastTabKey = 'last_tab';
  static const int _tabCount = 5;

  final SettingsService _service;

  int _focusMinutes = 25;
  int _shortBreakMinutes = 5;
  int _longBreakMinutes = 15;
  bool _deadlineReminders = true;
  bool _timerAlerts = true;
  int _lastTab = 0;
  bool _isLoaded = false;

  int get focusMinutes => _focusMinutes;
  int get shortBreakMinutes => _shortBreakMinutes;
  int get longBreakMinutes => _longBreakMinutes;
  bool get deadlineReminders => _deadlineReminders;
  bool get timerAlerts => _timerAlerts;
  int get lastTab => _lastTab;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    try {
      await _readSaved();
    } catch (_) {
      // Nothing could be read, so the default values stay in use.
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _readSaved() async {
    _focusMinutes = await _readMinutes(
      _focusKey,
      _focusMinutes,
      AppConstants.minFocus,
      AppConstants.maxFocus,
    );
    _shortBreakMinutes = await _readMinutes(
      _shortBreakKey,
      _shortBreakMinutes,
      AppConstants.minShortBreak,
      AppConstants.maxShortBreak,
    );
    _longBreakMinutes = await _readMinutes(
      _longBreakKey,
      _longBreakMinutes,
      AppConstants.minLongBreak,
      AppConstants.maxLongBreak,
    );
    _deadlineReminders =
        await _service.readBool(_remindersKey) ?? _deadlineReminders;
    _timerAlerts = await _service.readBool(_alertsKey) ?? _timerAlerts;
    final savedTab = await _service.readInt(_lastTabKey) ?? 0;
    _lastTab = savedTab >= 0 && savedTab < _tabCount ? savedTab : 0;
  }

  Future<int> _readMinutes(String key, int fallback, int min, int max) async {
    final saved = await _service.readInt(key);
    if (saved == null || saved < min || saved > max) return fallback;
    return saved;
  }

  void setFocusMinutes(int value) {
    _focusMinutes = value;
    notifyListeners();
    _service.writeInt(_focusKey, value);
  }

  void setShortBreakMinutes(int value) {
    _shortBreakMinutes = value;
    notifyListeners();
    _service.writeInt(_shortBreakKey, value);
  }

  void setLongBreakMinutes(int value) {
    _longBreakMinutes = value;
    notifyListeners();
    _service.writeInt(_longBreakKey, value);
  }

  void setDeadlineReminders(bool value) {
    _deadlineReminders = value;
    notifyListeners();
    _service.writeBool(_remindersKey, value);
  }

  void setTimerAlerts(bool value) {
    _timerAlerts = value;
    notifyListeners();
    _service.writeBool(_alertsKey, value);
  }

  void setLastTab(int index) {
    _lastTab = index;
    _service.writeInt(_lastTabKey, index);
  }
}
