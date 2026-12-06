import 'dart:convert';
import 'package:travel_seluna_app/utils/constants/storage_keys.dart';
import 'package:travel_seluna_app/services/storage/secure_storage_service.dart';

class TokenManager {
  TokenManager(this._secureStorage);

  final SecureStorageService _secureStorage;

  /// In-memory mirror of "a usable access token exists". Route guards need a
  /// synchronous answer, so this is kept in sync by [restore], [saveTokens]
  /// and [clear].
  static bool hasSession = false;

  /// Loads the persisted token once at startup and primes [hasSession].
  Future<void> restore() async {
    hasSession = await isAuthenticated;
  }

  Future<String?> get accessToken =>
      _secureStorage.read(StorageKeys.accessToken);

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _secureStorage.write(StorageKeys.accessToken, accessToken);
    hasSession = accessToken.trim().isNotEmpty;
    if (refreshToken != null) {
      await _secureStorage.write(StorageKeys.refreshToken, refreshToken);
    }
  }

  Future<void> clear() async {
    hasSession = false;
    await _secureStorage.delete(StorageKeys.accessToken);
    await _secureStorage.delete(StorageKeys.refreshToken);
  }

  /// Parses a JWT payload and checks if the token has expired.
  static bool isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return false; // Non-JWT or opaque tokens remain valid until cleared
      }
      var payload = parts[1];
      // Normalize base64 url padding
      final mod = payload.length % 4;
      if (mod == 2) {
        payload += '==';
      } else if (mod == 3) {
        payload += '=';
      }
      final decodedBytes = base64Url.decode(payload);
      final jsonMap =
          jsonDecode(utf8.decode(decodedBytes)) as Map<String, dynamic>;
      if (jsonMap.containsKey('exp')) {
        final exp = jsonMap['exp'];
        if (exp is int) {
          final expDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
          return DateTime.now().isAfter(expDate);
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Returns true if an access token exists and has NOT expired.
  Future<bool> get isAuthenticated async {
    final token = await accessToken;
    if (token == null ||
        token.trim().isEmpty ||
        token == 'null' ||
        token == 'undefined') {
      return false;
    }
    if (isTokenExpired(token)) {
      await clear();
      return false;
    }
    return true;
  }

  /// Returns the token expiry date if available.
  Future<DateTime?> get tokenExpirationDate async {
    final token = await accessToken;
    if (token == null) return null;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      var payload = parts[1];
      final mod = payload.length % 4;
      if (mod == 2) payload += '==';
      if (mod == 3) payload += '=';
      final decodedBytes = base64Url.decode(payload);
      final jsonMap =
          jsonDecode(utf8.decode(decodedBytes)) as Map<String, dynamic>;
      final exp = jsonMap['exp'];
      if (exp is int) {
        return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      }
    } catch (_) {}
    return null;
  }
}
