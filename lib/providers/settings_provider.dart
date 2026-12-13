import 'package:flutter/foundation.dart';

import '../services/settings_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._service);

  static const String _focusKey = 'focus_minutes';
  static const String _shortBreakKey = 'short_break_minutes';
  static const String _longBreakKey = 'long_break_minutes';
  static const String _remindersKey = 'deadline_reminders';
  static const String _alertsKey = 'timer_alerts';

  final SettingsService _service;

  int _focusMinutes = 25;
  int _shortBreakMinutes = 5;
  int _longBreakMinutes = 15;
  bool _deadlineReminders = true;
  bool _timerAlerts = true;

  int get focusMinutes => _focusMinutes;
  int get shortBreakMinutes => _shortBreakMinutes;
  int get longBreakMinutes => _longBreakMinutes;
  bool get deadlineReminders => _deadlineReminders;
  bool get timerAlerts => _timerAlerts;

  Future<void> load() async {
    try {
      _focusMinutes = await _service.readInt(_focusKey) ?? _focusMinutes;
      _shortBreakMinutes =
          await _service.readInt(_shortBreakKey) ?? _shortBreakMinutes;
      _longBreakMinutes =
          await _service.readInt(_longBreakKey) ?? _longBreakMinutes;
      _deadlineReminders =
          await _service.readBool(_remindersKey) ?? _deadlineReminders;
      _timerAlerts = await _service.readBool(_alertsKey) ?? _timerAlerts;
      notifyListeners();
    } catch (error) {
      debugPrint('Could not load settings: $error');
    }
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
}
