import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/storage/secure_storage_service.dart';

/// Provider for app theme mode (Light / Dark).
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final SecureStorageService storage = ref.watch(secureStorageProvider);
  return ThemeModeNotifier(storage);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._storage) : super(ThemeMode.light) {
    _loadPersistedTheme();
  }

  final SecureStorageService _storage;

  bool get isDark => state == ThemeMode.dark;

  Future<void> _loadPersistedTheme() async {
    final String? saved = await _storage.readThemeMode();
    if (saved == 'dark') {
      state = ThemeMode.dark;
    } else if (saved == 'light') {
      state = ThemeMode.light;
    }
  }

  void toggle() {
    setMode(state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
  }

  void setMode(ThemeMode mode) {
    state = mode;
    unawaited(_storage.writeThemeMode(mode == ThemeMode.dark ? 'dark' : 'light'));
  }
}
