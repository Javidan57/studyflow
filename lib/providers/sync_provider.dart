import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/sync_service.dart';

class SyncProvider extends ChangeNotifier {
  SyncProvider(this._service, {this.delay = const Duration(seconds: 3)});

  final SyncService _service;
  final Duration delay;
  StreamSubscription<bool>? _subscription;
  Timer? _timer;
  String? _uid;
  bool _wasOnline = false;
  bool _isOffline = false;
  DateTime? _lastSync;

  bool get isOffline => _isOffline;
  DateTime? get lastSync => _lastSync;

  void updateUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _subscription?.cancel();
    _stopTimer();
    _wasOnline = false;
    _isOffline = false;
    _lastSync = null;
    if (uid == null) return;
    _loadLastSync(uid);
    _subscription = _service.watchIsFromCache(uid).listen(
          (fromCache) => fromCache ? _onCachedData(uid) : _onServerData(uid),
          onError: (_) {},
        );
  }

  Future<void> _loadLastSync(String uid) async {
    final saved = await _service.readLastSync(uid);
    if (uid != _uid || _lastSync != null) return;
    _lastSync = saved;
    notifyListeners();
  }

  // Waits a moment, because the cache is also shown briefly at every start.
  void _onCachedData(String uid) {
    if (_wasOnline) _updateLastSync(uid);
    _wasOnline = false;
    _timer ??= Timer(delay, () {
      _isOffline = true;
      notifyListeners();
    });
  }

  void _onServerData(String uid) {
    _stopTimer();
    _wasOnline = true;
    _isOffline = false;
    _updateLastSync(uid);
    notifyListeners();
  }

  void _updateLastSync(String uid) {
    final now = DateTime.now();
    _lastSync = now;
    _service.saveLastSync(uid, now);
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _stopTimer();
    super.dispose();
  }
}
