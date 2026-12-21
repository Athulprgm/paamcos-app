import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/localization/app_language.dart';
import 'package:multicred_agent/core/storage/secure_storage_service.dart';

/// Provider for app language state.
final appLanguageProvider =
    StateNotifierProvider<AppLanguageNotifier, AppLanguage>((ref) {
  final SecureStorageService storage = ref.watch(secureStorageProvider);
  return AppLanguageNotifier(storage);
});

/// Provider for active Flutter [Locale].
final activeLocaleProvider = Provider<Locale>((ref) {
  final AppLanguage language = ref.watch(appLanguageProvider);
  return language.locale;
});

/// Alias for [activeLocaleProvider] used by root app wiring.
final localeProvider = activeLocaleProvider;

class AppLanguageNotifier extends StateNotifier<AppLanguage> {
  AppLanguageNotifier(this._storage) : super(AppLanguage.english) {
    unawaited(_loadSavedLanguage());
  }

  final SecureStorageService _storage;

  Future<void> _loadSavedLanguage() async {
    final String? saved = await _storage.readLanguage();
    if (!mounted || saved == null || saved.isEmpty) return;
    state = AppLanguage.fromCode(saved);
  }

  void setLanguage(AppLanguage language) {
    state = language;
    unawaited(_storage.writeLanguage(language.code));
  }
}
