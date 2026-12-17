import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/vault_item.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/key_vault_badge.dart';

/// Identifies which actor card a [NetworkNode] represents.
enum NetworkNodeType { browser, server, ca }

/// Visual node card for Browser (Client), Web Server, or Certificate Authority.
/// Supports [compact] mode for the vertical mobile stage.
class NetworkNode extends StatelessWidget {
  const NetworkNode({
    super.key,
    required this.type,
    required this.vaultItems,
    required this.stepNumber,
    required this.stepProgress,
    required this.ambientValue,
    required this.language,
    this.isBrowserHttps = false,
    this.isBrowserVerified = false,
    this.isCaScanning = false,
    this.isCaVerifiedFlash = false,
    this.isSyncedCommonKey = false,
    this.compact = false,
  });

  final NetworkNodeType type;
  final List<VaultItem> vaultItems;
  final int stepNumber;
  final double stepProgress;
  final double ambientValue;
  final AppLanguage language;
  final bool isBrowserHttps;
  final bool isBrowserVerified;
  final bool isCaScanning;
  final bool isCaVerifiedFlash;
  final bool isSyncedCommonKey;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case NetworkNodeType.browser:
        return _buildBrowserCard();
      case NetworkNodeType.server:
        return _buildServerCard();
      case NetworkNodeType.ca:
        return _buildCaCard();
    }
  }

  Widget _buildBrowserCard() {
    final pulseWave = 0.5 + 0.5 * math.sin(ambientValue * 6 * math.pi);
    final isDanger = stepNumber == 1;
    final borderColor = isSyncedCommonKey
        ? AppColors.commonKey.withValues(alpha: 0.75 + 0.25 * pulseWave)
        : (isDanger
            ? AppColors.danger.withValues(alpha: 0.7)
            : (isBrowserVerified
                ? AppColors.commonKey.withValues(alpha: 0.75)
                : AppColors.publicKey.withValues(alpha: 0.45)));

    return _NodeShell(
      borderColor: borderColor,
      glowColor: isSyncedCommonKey
          ? AppColors.commonKey.withValues(alpha: 0.18 + 0.14 * pulseWave)
          : (isDanger
              ? AppColors.danger.withValues(alpha: 0.14)
              : AppColors.publicKey.withValues(alpha: 0.1)),
      padding: EdgeInsets.all(compact ? 9 : 11),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _NodeHeader(
            icon: Icons.laptop_mac_rounded,
            accent: isDanger ? AppColors.danger : AppColors.publicKey,
            title: AppStrings.browserTitle.resolve(language),
            subtitle: AppStrings.browserSubtitle.resolve(language),
            language: language,
            compact: compact,
          ),
          SizedBox(height: compact ? 6 : 8),
          _BrowserAddressBar(
            isHttps: isBrowserHttps,
            isVerified: isBrowserVerified,
            isDanger: isDanger,
            ambientValue: ambientValue,
            language: language,
            compact: compact,
          ),
          if (stepNumber == 5 && stepProgress < 0.62) ...[
            SizedBox(height: compact ? 6 : 8),
            _ClientKeyLockingBox(
              stepProgress: stepProgress,
              language: language,
            ),
          ],
          SizedBox(height: compact ? 6 : 8),
          KeyVault(
            items: vaultItems,
            ambientValue: ambientValue,
            language: language,
            isSyncedPulse: isSyncedCommonKey,
            compact: compact,
          ),
        ],
      ),
    );
  }

  Widget _buildServerCard() {
    final pulseWave = 0.5 + 0.5 * math.sin(ambientValue * 6 * math.pi);
    final borderColor = isSyncedCommonKey
        ? AppColors.commonKey.withValues(alpha: 0.75 + 0.25 * pulseWave)
        : AppColors.privateKey.withValues(alpha: 0.55);

    return _NodeShell(
      borderColor: borderColor,
      glowColor: isSyncedCommonKey
          ? AppColors.commonKey.withValues(alpha: 0.18 + 0.14 * pulseWave)
          : AppColors.privateKey.withValues(alpha: 0.1),
      padding: EdgeInsets.all(compact ? 9 : 11),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _NodeHeader(
            icon: Icons.dns_rounded,
            accent: AppColors.privateKey,
            title: AppStrings.serverTitle.resolve(language),
            subtitle: AppStrings.serverSubtitle.resolve(language),
            language: language,
            compact: compact,
          ),
          if (stepNumber == 6 && stepProgress < 0.78) ...[
            SizedBox(height: compact ? 6 : 8),
            _ServerKeyUnlockBox(
              stepProgress: stepProgress,
              language: language,
            ),
          ],
          SizedBox(height: compact ? 6 : 8),
          KeyVault(
            items: vaultItems,
            ambientValue: ambientValue,
            language: language,
            isSyncedPulse: isSyncedCommonKey,
            compact: compact,
          ),
        ],
      ),
    );
  }

  Widget _buildCaCard() {
    final active = stepNumber == 4;
    final showExpandedCa = !compact || stepNumber == 3 || stepNumber == 4;
    final borderColor = isCaVerifiedFlash
        ? AppColors.commonKey
        : (active
            ? AppColors.certificate
            : AppColors.certificate.withValues(alpha: 0.5));

    return _NodeShell(
      borderColor: borderColor,
      glowColor: isCaVerifiedFlash
          ? AppColors.commonKey.withValues(alpha: 0.24)
          : (active
              ? AppColors.certificate.withValues(alpha: 0.24)
              : AppColors.certificate.withValues(alpha: 0.08)),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 7 : 10,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: compact ? 26 : 30,
                height: compact ? 26 : 30,
                decoration: BoxDecoration(
                  color: AppColors.certificate.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.certificate.withValues(alpha: 0.6),
                  ),
                ),
                child: Icon(
                  Icons.verified_user_rounded,
                  size: compact ? 15 : 17,
                  color: AppColors.certificate,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.caTitle.resolve(language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.ui(
                        language,
                        fontSize: compact ? 12 : 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (!compact)
                      Text(
                        AppStrings.caSubtitle.resolve(language),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.ui(
                          language,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.certificate,
                        ),
                      ),
                  ],
                ),
              ),
              if (compact && !showExpandedCa)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDeep,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: AppColors.certificate.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    AppStrings.caCompactIdle.resolve(language),
                    style: AppFonts.ui(
                      language,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.certificate,
                    ),
                  ),
                ),
            ],
          ),
          if (showExpandedCa) ...[
            const SizedBox(height: 6),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: isCaScanning
                  ? Container(
                      key: const ValueKey('ca_scanning'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.certificate.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.certificate.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Transform.rotate(
                            angle: ambientValue * 10 * math.pi,
                            child: const Icon(
                              Icons.sync_rounded,
                              size: 14,
                              color: AppColors.certificate,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              AppStrings.caScanningNotice.resolve(language),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppFonts.ui(
                                language,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : isCaVerifiedFlash
                      ? Container(
                          key: const ValueKey('ca_verified'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.commonKey.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.commonKey),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 14,
                                color: AppColors.commonKey,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  AppStrings.caVerifiedNotice.resolve(language),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppFonts.ui(
                                    language,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.commonKey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Container(
                          key: const ValueKey('ca_idle'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceDeep,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.border.withValues(alpha: 0.7),
                            ),
                          ),
                          child: Text(
                            AppStrings.caIdleNotice.resolve(language),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.ui(
                              language,
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NodeShell extends StatelessWidget {
  const _NodeShell({
    required this.borderColor,
    required this.glowColor,
    required this.child,
    this.padding = const EdgeInsets.all(11),
  });

  final Color borderColor;
  final Color glowColor;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: glowColor,
            blurRadius: 18,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _NodeHeader extends StatelessWidget {
  const _NodeHeader({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.language,
    this.compact = false,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final AppLanguage language;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: compact ? 28 : 34,
          height: compact ? 28 : 34,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(compact ? 8 : 10),
            border: Border.all(color: accent.withValues(alpha: 0.55)),
          ),
          child: Icon(icon, size: compact ? 16 : 19, color: accent),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: compact
              ? Row(
                  children: [
                    Text(
                      title,
                      style: AppFonts.ui(
                        language,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.ui(
                          language,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.ui(
                        language,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.ui(
                        language,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: accent,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _BrowserAddressBar extends StatelessWidget {
  const _BrowserAddressBar({
    required this.isHttps,
    required this.isVerified,
    required this.isDanger,
    required this.ambientValue,
    required this.language,
    this.compact = false,
  });

  final bool isHttps;
  final bool isVerified;
  final bool isDanger;
  final double ambientValue;
  final AppLanguage language;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pulse = 0.5 + 0.5 * math.sin(ambientValue * 6 * math.pi);
    final Color barColor = isVerified
        ? AppColors.commonKey
        : (isDanger ? AppColors.danger : AppColors.clientHello);
    final String url = isHttps ? 'https://mybank.com' : 'http://mybank.com';
    final String statusText = isVerified
        ? AppStrings.addressVerified.resolve(language)
        : (isDanger
            ? AppStrings.addressUnsafe.resolve(language)
            : AppStrings.addressNegotiating.resolve(language));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: isVerified
            ? AppColors.commonKey.withValues(alpha: 0.14)
            : (isDanger
                ? AppColors.danger.withValues(alpha: 0.13)
                : AppColors.surfaceDeep),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: barColor.withValues(
            alpha: isVerified ? (0.65 + 0.35 * pulse) : 0.65,
          ),
          width: isVerified ? 1.4 : 1,
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Icon(
              isVerified
                  ? Icons.lock_rounded
                  : (isDanger
                      ? Icons.no_encryption_rounded
                      : Icons.lock_open_rounded),
              size: 14,
              color: barColor,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                url,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.mono(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isVerified
                      ? AppColors.commonKey
                      : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: barColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                statusText,
                style: AppFonts.ui(
                  language,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: barColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Step 5 micro-animation inside the Browser: creates Common Key and locks it
/// inside an encrypted box using the Server's Public Key.
class _ClientKeyLockingBox extends StatelessWidget {
  const _ClientKeyLockingBox({
    required this.stepProgress,
    required this.language,
  });

  final double stepProgress;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final isLocked = stepProgress >= 0.28;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: (isLocked ? AppColors.publicKey : AppColors.commonKey)
            .withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isLocked ? AppColors.publicKey : AppColors.commonKey,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isLocked ? Icons.lock_rounded : Icons.auto_awesome_rounded,
            size: 14,
            color: isLocked ? AppColors.publicKey : AppColors.commonKey,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              isLocked
                  ? AppStrings.clientLockingKey.resolve(language)
                  : AppStrings.clientGeneratingKey.resolve(language),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.ui(
                language,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Step 6 micro-animation inside the Server: unlocks the encrypted box with
/// the Server's Private Key to extract the Common Key.
class _ServerKeyUnlockBox extends StatelessWidget {
  const _ServerKeyUnlockBox({
    required this.stepProgress,
    required this.language,
  });

  final double stepProgress;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final isUnlocked = stepProgress >= 0.44;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: (isUnlocked ? AppColors.commonKey : AppColors.privateKey)
            .withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isUnlocked ? AppColors.commonKey : AppColors.privateKey,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isUnlocked ? Icons.lock_open_rounded : Icons.vpn_key_rounded,
            size: 14,
            color: isUnlocked ? AppColors.commonKey : AppColors.privateKey,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              isUnlocked
                  ? AppStrings.serverExtractedKey.resolve(language)
                  : AppStrings.serverUnlockingKey.resolve(language),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.ui(
                language,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
