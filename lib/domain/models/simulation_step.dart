import 'package:flutter/material.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';

/// High-level phase of the HTTPS / TLS Handshake lesson.
enum SimulationStage {
  beforeConnection,
  connection,
  keyExchange,
  dataCommunication,
}

extension SimulationStageX on SimulationStage {
  String badgeLabel(AppLanguage language) {
    switch (this) {
      case SimulationStage.beforeConnection:
        return language.isArabic ? 'قبل الاتصال' : 'Before Connection';
      case SimulationStage.connection:
        return language.isArabic
            ? 'المرحلة ١: بدء الاتصال'
            : 'Stage 1: Connection';
      case SimulationStage.keyExchange:
        return language.isArabic
            ? 'المرحلة ٢: تبادل المفتاح'
            : 'Stage 2: Key Exchange';
      case SimulationStage.dataCommunication:
        return language.isArabic
            ? 'المرحلة ٣: تبادل البيانات'
            : 'Stage 3: Data Communication';
    }
  }

  Color get accentColor {
    switch (this) {
      case SimulationStage.beforeConnection:
        return AppColors.danger;
      case SimulationStage.connection:
        return AppColors.publicKey;
      case SimulationStage.keyExchange:
        return AppColors.privateKey;
      case SimulationStage.dataCommunication:
        return AppColors.commonKey;
    }
  }
}

/// Exact cryptographic technique demonstrated in a step.
enum CryptoMethod {
  none,
  tlsInitiation,
  pkiCertificate,
  caVerification,
  rsaEncrypt,
  rsaDecrypt,
  symmetricCommonKey,
}

extension CryptoMethodX on CryptoMethod {
  String title(AppLanguage language) {
    switch (this) {
      case CryptoMethod.none:
        return language.isArabic
            ? 'بروتوكول HTTP (بدون تشفير)'
            : 'HTTP (No Encryption)';
      case CryptoMethod.tlsInitiation:
        return language.isArabic
            ? 'بدء مصافحة TLS الآمنة'
            : 'TLS Handshake Initiation';
      case CryptoMethod.pkiCertificate:
        return language.isArabic
            ? 'التشفير بالمفتاح العام والشهادات'
            : 'Public-key Cryptography (PKI)';
      case CryptoMethod.caVerification:
        return language.isArabic
            ? 'التحقق عبر جهة التصديق (CA)'
            : 'CA Digital Signature Check';
      case CryptoMethod.rsaEncrypt:
        return language.isArabic
            ? 'التشفير بالمفتاح العام (قفل RSA)'
            : 'Public-key Cryptography (RSA Lock)';
      case CryptoMethod.rsaDecrypt:
        return language.isArabic
            ? 'فك التشفير بالمفتاح الخاص (RSA)'
            : 'Public-key Cryptography (RSA Unlock)';
      case CryptoMethod.symmetricCommonKey:
        return language.isArabic
            ? 'التشفير بالمفتاح المشترك السريع'
            : 'Common-key Cryptography (Symmetric)';
    }
  }

  String subtitle(AppLanguage language) {
    switch (this) {
      case CryptoMethod.none:
        return language.isArabic
            ? 'اتصال مكشوف يقرؤه أي متطفل'
            : 'Unprotected plaintext traffic';
      case CryptoMethod.tlsInitiation:
        return language.isArabic
            ? 'طلب تأسيس قناة اتصال مشفرة'
            : 'Requesting an encrypted TLS session';
      case CryptoMethod.pkiCertificate:
        return language.isArabic
            ? 'مشاركة المفتاح العام والشهادة الرقمية'
            : 'Sharing server certificate & public key';
      case CryptoMethod.caVerification:
        return language.isArabic
            ? 'تأكيد هوية الموقع ومنع التزوير'
            : 'Confirming identity via trusted CA';
      case CryptoMethod.rsaEncrypt:
        return language.isArabic
            ? 'حماية المفتاح المشترك بقفله بالمفتاح العام'
            : 'Locking Common Key with Public Key';
      case CryptoMethod.rsaDecrypt:
        return language.isArabic
            ? 'استخراج المفتاح المشترك بالمفتاح الخاص السري'
            : 'Unlocking with secret Private Key';
      case CryptoMethod.symmetricCommonKey:
        return language.isArabic
            ? 'تشفير متماثل فائق السرعة للبيانات'
            : 'High-speed symmetric data encryption';
    }
  }

  IconData get icon {
    switch (this) {
      case CryptoMethod.none:
        return Icons.no_encryption_gmailerrorred_rounded;
      case CryptoMethod.tlsInitiation:
        return Icons.handshake_rounded;
      case CryptoMethod.pkiCertificate:
        return Icons.badge_rounded;
      case CryptoMethod.caVerification:
        return Icons.verified_user_rounded;
      case CryptoMethod.rsaEncrypt:
        return Icons.enhanced_encryption_rounded;
      case CryptoMethod.rsaDecrypt:
        return Icons.key_rounded;
      case CryptoMethod.symmetricCommonKey:
        return Icons.bolt_rounded;
    }
  }

  Color get color {
    switch (this) {
      case CryptoMethod.none:
        return AppColors.danger;
      case CryptoMethod.tlsInitiation:
        return AppColors.clientHello;
      case CryptoMethod.pkiCertificate:
        return AppColors.publicKey;
      case CryptoMethod.caVerification:
        return AppColors.certificate;
      case CryptoMethod.rsaEncrypt:
        return AppColors.publicKey;
      case CryptoMethod.rsaDecrypt:
        return AppColors.privateKey;
      case CryptoMethod.symmetricCommonKey:
        return AppColors.commonKey;
    }
  }
}

/// Risk level shown in the Eavesdropper / Hacker readout card.
enum HackerSeverity {
  danger,
  neutral,
  safe,
  blocked,
}

extension HackerSeverityX on HackerSeverity {
  Color get color {
    switch (this) {
      case HackerSeverity.danger:
        return AppColors.danger;
      case HackerSeverity.neutral:
        return AppColors.textSecondary;
      case HackerSeverity.safe:
        return AppColors.publicKey;
      case HackerSeverity.blocked:
        return AppColors.commonKey;
    }
  }
}

/// What an attacker sniffing the network wire observes during a given step.
@immutable
class HackerInspection {
  const HackerInspection({
    required this.severity,
    required this.headline,
    required this.statusBadge,
    required this.interceptedPayload,
    required this.detail,
    this.triggerProgress = 0.0,
  });

  final HackerSeverity severity;
  final LocalizedText headline;
  final LocalizedText statusBadge;
  final LocalizedText interceptedPayload;
  final LocalizedText detail;

  /// Normalized step progress [0.0..1.0] when the packet reaches the wire tap.
  final double triggerProgress;

  bool isActiveAt(double progress) => progress >= triggerProgress;
}

/// Immutable educational definition of one step in the 7-step simulation.
@immutable
class SimulationStep {
  const SimulationStep({
    required this.stepNumber,
    required this.shortLabel,
    required this.title,
    required this.stage,
    required this.cryptoMethod,
    required this.whatHappens,
    required this.whyItMatters,
    required this.animationDuration,
    required this.hackerInspection,
    this.goldenRule,
  });

  final int stepNumber;
  final LocalizedText shortLabel;
  final LocalizedText title;
  final SimulationStage stage;
  final CryptoMethod cryptoMethod;
  final LocalizedText whatHappens;
  final LocalizedText whyItMatters;
  final LocalizedText? goldenRule;
  final Duration animationDuration;
  final HackerInspection hackerInspection;
}
