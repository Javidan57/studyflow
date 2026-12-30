import 'dart:async';

class SaveHelper {
  static const Duration limit = Duration(seconds: 3);

  // Firestore stores a change on the device first and sends it later when
  // offline. Returns true if the server confirmed it, false if it is waiting.
  static Future<bool> confirmed(
    Future<void> write, {
    Duration limit = SaveHelper.limit,
  }) async {
    try {
      await write.timeout(limit);
      return true;
    } on TimeoutException {
      return false;
    }
  }
}
