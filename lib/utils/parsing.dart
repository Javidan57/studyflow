import 'package:cloud_firestore/cloud_firestore.dart';

class Parsing {
  static String string(Object? value, [String fallback = '']) {
    return value is String ? value : fallback;
  }

  static String? optionalString(Object? value) {
    return value is String && value.isNotEmpty ? value : null;
  }

  static int integer(Object? value, [int fallback = 0]) {
    return value is num ? value.toInt() : fallback;
  }

  static bool boolean(Object? value, [bool fallback = false]) {
    return value is bool ? value : fallback;
  }

  static DateTime? date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
