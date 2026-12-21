import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keys persisted in [FlutterSecureStorage].
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const String tokenKey = 'multicred_agent_token';
  static const String cachedUserKey = 'multicred_agent_cached_user';
  static const String themeModeKey = 'pristine_agent_theme_mode';
  static const String languageKey = 'pristine_agent_language';
  static const String getStartedCompletedKey =
      'pristine_agent_get_started_completed';

  final FlutterSecureStorage _storage;

  Future<String?> readThemeMode() async {
    try {
      return await _storage.read(key: themeModeKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeThemeMode(String mode) async {
    try {
      await _storage.write(key: themeModeKey, value: mode);
    } catch (_) {
      // ignore
    }
  }

  Future<String?> readLanguage() async {
    try {
      return await _storage.read(key: languageKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeLanguage(String code) async {
    try {
      await _storage.write(key: languageKey, value: code);
    } catch (_) {
      // ignore
    }
  }

  Future<bool> readGetStartedCompleted() async {
    try {
      final String? value = await _storage.read(key: getStartedCompletedKey);
      return value == 'true';
    } catch (_) {
      return false;
    }
  }

  Future<void> writeGetStartedCompleted(bool completed) async {
    try {
      await _storage.write(
        key: getStartedCompletedKey,
        value: completed ? 'true' : 'false',
      );
    } catch (_) {
      // ignore
    }
  }

  Future<String?> readToken() async {
    try {
      return await _storage.read(key: tokenKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeToken(String token) async {
    try {
      await _storage.write(key: tokenKey, value: token);
    } catch (_) {
      // ignore
    }
  }

  Future<void> deleteToken() async {
    try {
      await _storage.delete(key: tokenKey);
    } catch (_) {
      // ignore
    }
  }

  Future<String?> readCachedUser() async {
    try {
      return await _storage.read(key: cachedUserKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeCachedUser(String json) async {
    try {
      await _storage.write(key: cachedUserKey, value: json);
    } catch (_) {
      // ignore
    }
  }

  Future<void> deleteCachedUser() async {
    try {
      await _storage.delete(key: cachedUserKey);
    } catch (_) {
      // ignore
    }
  }

  Future<void> clearAll() async {
    try {
      await Future.wait(<Future<void>>[
        deleteToken(),
        deleteCachedUser(),
      ]);
    } catch (_) {
      // ignore
    }
  }
}

/// In-memory bearer token cache mirrored to [SecureStorageService].
///
/// Keeps the token synchronous for the Dio interceptor while the repository
/// persists it durably on every mutation.
class AuthTokenStore {
  AuthTokenStore(this._storage);

  final SecureStorageService _storage;

  String? _token;
  bool _loaded = false;

  String? get token => _token;
  bool get hasToken => _token != null && _token!.isNotEmpty;
  bool get isMockToken => _token != null && _token!.startsWith('mock-token-');

  /// Idempotent hydration from disk (awaited before the first request).
  Future<void> load() async {
    if (_loaded) return;
    _token = await _storage.readToken();
    _loaded = true;
  }

  Future<void> setToken(String? token) async {
    _token = token;
    _loaded = true;
    if (token == null || token.isEmpty) {
      await _storage.deleteToken();
    } else {
      await _storage.writeToken(token);
    }
  }
}

/// Secure storage singleton.
final secureStorageProvider =
    Provider<SecureStorageService>((ref) => SecureStorageService());

/// In-memory bearer token cache shared by the repository and the interceptor.
final authTokenStoreProvider = Provider<AuthTokenStore>(
  (ref) => AuthTokenStore(ref.watch(secureStorageProvider)),
);
