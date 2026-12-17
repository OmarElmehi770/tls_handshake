import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tls_handshake/domain/models/app_language.dart';

/// Color tokens for the dark cybersecurity / TLS simulation aesthetic.
abstract final class AppColors {
  static const Color background = Color(0xFF0F172A);
  static const Color surface = Color(0xFF1E293B);
  static const Color surfaceElevated = Color(0xFF263449);
  static const Color surfaceDeep = Color(0xFF0B1221);
  static const Color border = Color(0xFF334155);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);

  /// Neon cyan for Public Key (asymmetric encryption key).
  static const Color publicKey = Color(0xFF22D3EE);

  /// Amber / gold for Private Key (strictly kept inside Server).
  static const Color privateKey = Color(0xFFF59E0B);

  /// Emerald green for Common / Symmetric Key & Verified security states.
  static const Color commonKey = Color(0xFF10B981);

  /// Purple for Digital Certificates & Certificate Authority (CA).
  static const Color certificate = Color(0xFFA855F7);

  /// Crimson red for unencrypted HTTP & Eavesdropper danger alerts.
  static const Color danger = Color(0xFFEF4444);

  /// Sky blue for TLS handshake initiation (Client Hello).
  static const Color clientHello = Color(0xFF38BDF8);
}

/// Typography helpers supporting Cairo (Arabic), Inter (English), and
/// JetBrains Mono (payloads/code).
abstract final class AppFonts {
  /// Toggle off in automated widget tests so offline test runners do not
  /// attempt network fetches for Google Fonts.
  static bool useGoogleFonts = true;

  static TextStyle ui(
    AppLanguage language, {
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) {
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? AppColors.textPrimary,
      height: height,
    );
    if (!useGoogleFonts) {
      return base;
    }
    return language.isArabic
        ? GoogleFonts.cairo(textStyle: base)
        : GoogleFonts.inter(textStyle: base);
  }

  static TextStyle arabic({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) =>
      ui(
        AppLanguage.ar,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
      );

  static TextStyle mono({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
  }) {
    final base = TextStyle(
      fontFamily: 'monospace',
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? AppColors.textPrimary,
      letterSpacing: letterSpacing,
    );
    if (!useGoogleFonts) {
      return base;
    }
    return GoogleFonts.jetBrainsMono(textStyle: base);
  }
}

/// Application-wide dark theme configuration.
abstract final class AppTheme {
  static ThemeData darkTheme({AppLanguage language = AppLanguage.ar}) {
    final base = ThemeData.dark(useMaterial3: true);
    String? fontFamily;
    if (AppFonts.useGoogleFonts) {
      fontFamily = language.isArabic
          ? GoogleFonts.cairo().fontFamily
          : GoogleFonts.inter().fontFamily;
    }

    final TextTheme textTheme = base.textTheme.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
      fontFamily: fontFamily,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.publicKey,
        secondary: AppColors.commonKey,
        tertiary: AppColors.certificate,
        error: AppColors.danger,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.surfaceDeep,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        textStyle: AppFonts.ui(
          language,
          fontSize: 12,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
