/// Application environment configuration for the Multicred Field Agent portal.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/secure_storage_service.dart';

/// Master data-source toggle.
///
/// `true`  -> every repository is served by the in-memory `MockAgentDatabase`
///            (offline demo mode, no network required).
/// `false` -> repositories perform real Dio calls against [AppEnv.baseUrl].
const bool kUseMockApi = false;

class AppEnv {
  AppEnv._();

  /// Reflects the top level [kUseMockApi] flag.
  static const bool useMockApi = kUseMockApi;

  /// Returns whether live API mode is active.
  static bool get useLiveApi => !useMockApi && !useLocalhost;

  /// Returns true if master mock API is enabled or current session uses a mock token.
  static bool isMockMode(Ref ref) {
    return kUseMockApi || ref.read(authTokenStoreProvider).isMockToken;
  }

  /// Live host URL of the Multicred Laravel API (Agent module).
  static const String liveHost = 'https://admin.paamcos.in/multicred-deposit-commission/public';

  /// Toggle between live server and local development server.
  /// Set to `false` for live server ([liveHost]).
  /// Set to `true` for local development server (127.0.0.1 / 10.0.2.2).
  static const bool useLocalhost = false;

  /// Localhost / LAN development URL of the Multicred Laravel API.
  static String get localhostHost {
    return 'http://192.168.220.43:8000';
  }

  /// Dynamic Host of the Multicred Laravel API.
  /// Resolves to:
  /// - Localhost `http://127.0.0.1:8000` if [useLocalhost] is true
  /// - Live server `https://admin.paamcos.in/multicred-deposit-commission` if [useLocalhost] is false
  /// - Can be overridden at runtime/build via `--dart-define=API_HOST=https://...`
  static String get apiHost {
    const String override = String.fromEnvironment('API_HOST');
    if (override.isNotEmpty) {
      return override.endsWith('/')
          ? override.substring(0, override.length - 1)
          : override;
    }

    if (useLocalhost) {
      return localhostHost;
    }

    return liveHost.endsWith('/')
        ? liveHost.substring(0, liveHost.length - 1)
        : liveHost;
  }

  /// Every agent-scoped call lives under this prefix.
  static const String apiVersionPath = '/api/v1/agent';

  /// Fully qualified base url (no trailing slash).
  static String get baseUrl => '$apiHost$apiVersionPath';

  /// Hard ceiling for any uploaded profile image (5 MB).
  static const int maxImageBytes = 5 * 1024 * 1024;

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const List<String> allowedImageExtensions = <String>[
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  ];

  static const List<String> allowedImageMimeTypes = <String>[
    'image/jpeg',
    'image/png',
    'image/webp',
  ];
}
