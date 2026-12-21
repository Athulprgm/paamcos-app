import 'package:flutter/material.dart';

/// Supported application languages.
enum AppLanguage {
  english('en', 'English', 'English', '🇬🇧'),
  malayalam('ml', 'Malayalam', 'മലയാളം', '🇮🇳'),
  dual('dual', 'Dual Language', 'English + മലയാളം', '🌐');

  const AppLanguage(this.code, this.englishName, this.nativeName, this.flag);

  final String code;
  final String englishName;
  final String nativeName;
  final String flag;

  String get displayName {
    switch (this) {
      case AppLanguage.english:
        return 'English';
      case AppLanguage.malayalam:
        return 'മലയാളം';
      case AppLanguage.dual:
        return 'English + മലയാളം (Dual)';
    }
  }

  Locale get locale {
    switch (this) {
      case AppLanguage.malayalam:
        return const Locale('ml', 'IN');
      case AppLanguage.english:
      case AppLanguage.dual:
        return const Locale('en', 'US');
    }
  }

  static AppLanguage fromCode(String? code) {
    if (code == 'ml') return AppLanguage.malayalam;
    if (code == 'dual') return AppLanguage.dual;
    return AppLanguage.english;
  }
}
