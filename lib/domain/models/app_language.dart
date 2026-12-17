import 'package:flutter/material.dart';

/// Supported UI languages for the educational simulator.
enum AppLanguage {
  ar,
  en,
}

extension AppLanguageX on AppLanguage {
  Locale get locale =>
      this == AppLanguage.ar ? const Locale('ar') : const Locale('en');

  TextDirection get textDirection =>
      this == AppLanguage.ar ? TextDirection.rtl : TextDirection.ltr;

  bool get isArabic => this == AppLanguage.ar;
  bool get isEnglish => this == AppLanguage.en;
}

/// Holds strict Arabic and English translations for a single UI or lesson string.
@immutable
class LocalizedText {
  const LocalizedText({
    required this.ar,
    required this.en,
  });

  final String ar;
  final String en;

  String resolve(AppLanguage language) =>
      language == AppLanguage.ar ? ar : en;
}
