import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keys persisted in [FlutterSecureStorage].
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const String tokenKey = 'multicred_agent_token';
  static const String cachedUserKey = 'multicred_agent_cached_user';
  static const String themeModeKey = 'pristine_agent_theme_mode';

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
      // Secure storage unavailable (e.g. tests) - ignore.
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
    await Future.wait(<Future<void>>[deleteToken(), deleteCachedUser()]);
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
