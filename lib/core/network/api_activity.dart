import 'package:flutter/foundation.dart';

/// Counts the requests the user is waiting for, so one loader can cover every
/// screen.
abstract final class ApiActivity {
  static final ValueNotifier<int> pending = ValueNotifier<int>(0);

  static Future<T> track<T>(Future<T> Function() call) async {
    pending.value++;
    try {
      return await call();
    } finally {
      pending.value--;
    }
  }

  /// Background work that should not cover the screen: sending a chat message,
  /// marking a notification read, flipping a switch and loading further pages.
  static bool isQuiet(
    String method,
    String path, [
    Map<String, dynamic>? query,
  ]) {
    if (method == 'GET') {
      return (int.tryParse('${query?['page'] ?? 1}') ?? 1) > 1;
    }
    return path.startsWith('/message') ||
        path.startsWith('/notification') ||
        path == '/user/notification-settings';
  }
}
