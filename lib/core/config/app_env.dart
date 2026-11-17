/// Application environment configuration for the Multicred Field Agent portal.
library;

/// Master data-source toggle.
///
/// `true`  -> every repository is served by the in-memory `MockAgentDatabase`
///            (offline demo mode, no network required).
/// `false` -> repositories perform real Dio calls against [AppEnv.baseUrl].
const bool kUseMockApi = true;

class AppEnv {
  AppEnv._();

  /// Reflects the top level [kUseMockApi] flag.
  static const bool useMockApi = kUseMockApi;

  /// Host of the Multicred Laravel API.
  static const String apiHost = 'https://api.multicred.example';

  /// Every agent-scoped call lives under this prefix.
  static const String apiVersionPath = '/api/v1/agent';

  /// Fully qualified base url (no trailing slash).
  static const String baseUrl = '$apiHost$apiVersionPath';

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
