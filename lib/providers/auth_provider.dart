import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AppAuthProvider extends ChangeNotifier {
  AppAuthProvider(this._service) {
    _subscription = _service.authStateChanges.listen((user) {
      _user = user;
      _isInitializing = false;
      notifyListeners();
    });
  }

  final AuthService _service;
  StreamSubscription<User?>? _subscription;
  User? _user;
  bool _isInitializing = true;

  User? get user => _user;
  String? get uid => _user?.uid;
  bool get isSignedIn => _user != null;
  bool get isInitializing => _isInitializing;
  String get email => _user?.email ?? '';

  String get fullName {
    final name = _user?.displayName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    return email.contains('@') ? email.split('@').first : 'Student';
  }

  String get firstName => fullName.split(' ').first;

  Future<String?> signIn({
    required String email,
    required String password,
  }) {
    return _run(() => _service.signIn(email: email, password: password));
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final error = await _run(
      () => _service.signUp(name: name, email: email, password: password),
    );
    if (error == null) {
      _user = _service.currentUser;
      notifyListeners();
    }
    return error;
  }

  Future<void> signOut() => _service.signOut();

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on FirebaseAuthException catch (error) {
      return AuthService.messageFor(error);
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
