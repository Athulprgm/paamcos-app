import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/storage/secure_storage_service.dart';

/// Notifier tracking whether the user has clicked Get Started or logged in once.
class GetStartedNotifier extends AsyncNotifier<bool> {
  static bool _memoryCache = false;

  @override
  Future<bool> build() async {
    if (_memoryCache) return true;
    final storage = ref.read(secureStorageProvider);
    final completed = await storage.readGetStartedCompleted();
    if (completed) {
      _memoryCache = true;
    }
    return _memoryCache;
  }

  /// Marks Get Started / Login completed so the Get Started screen is not shown again.
  Future<void> markCompleted() async {
    _memoryCache = true;
    final storage = ref.read(secureStorageProvider);
    await storage.writeGetStartedCompleted(true);
    state = const AsyncData<bool>(true);
  }
}

/// Provider for Get Started completion state.
final getStartedNotifierProvider =
    AsyncNotifierProvider<GetStartedNotifier, bool>(GetStartedNotifier.new);
