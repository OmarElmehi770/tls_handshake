import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/vault_item.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';

/// Displays a party's persistent cryptographic Keyring / Vault with pop-in
/// animations for newly arrived items and synchronized emerald pulse states.
class KeyVault extends StatelessWidget {
  const KeyVault({
    super.key,
    required this.items,
    required this.ambientValue,
    required this.language,
    this.isSyncedPulse = false,
    this.compact = false,
  });

  final List<VaultItem> items;
  final double ambientValue;
  final AppLanguage language;
  final bool isSyncedPulse;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pulseWave = 0.5 + 0.5 * math.sin(ambientValue * 6 * math.pi);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 6 : 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(compact ? 10 : 12),
        border: Border.all(
          color: isSyncedPulse
              ? AppColors.commonKey.withValues(alpha: 0.45 + 0.45 * pulseWave)
              : AppColors.border.withValues(alpha: 0.85),
          width: isSyncedPulse ? 1.5 : 1,
        ),
        boxShadow: isSyncedPulse
            ? [
                BoxShadow(
                  color: AppColors.commonKey
                      .withValues(alpha: 0.16 + 0.18 * pulseWave),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.inventory_2_rounded,
                size: compact ? 12 : 13,
                color: isSyncedPulse
                    ? AppColors.commonKey
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  AppStrings.vaultTitle.resolve(language),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.ui(
                    language,
                    fontSize: compact ? 10 : 10.5,
                    fontWeight: FontWeight.w700,
                    color: isSyncedPulse
                        ? AppColors.commonKey
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 4 : 6),
          if (items.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: compact ? 3 : 8),
              child: Center(
                child: Text(
                  AppStrings.vaultEmpty.resolve(language),
                  style: AppFonts.ui(
                    language,
                    fontSize: compact ? 10 : 11,
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                  ),
                ),
              ),
            )
          else if (compact)
            Wrap(
              spacing: 6,
              runSpacing: 5,
              children: [
                for (final item in items)
                  KeyVaultBadge(
                    key: ValueKey('compact_${item.id}'),
                    item: item,
                    ambientValue: ambientValue,
                    language: language,
                    compact: true,
                  ),
              ],
            )
          else
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: 5),
                  KeyVaultBadge(
                    key: ValueKey(items[i].id),
                    item: items[i],
                    ambientValue: ambientValue,
                    language: language,
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

/// Individual badge inside a KeyVault with animated entrance and glow.
class KeyVaultBadge extends StatelessWidget {
  const KeyVaultBadge({
    super.key,
    required this.item,
    required this.ambientValue,
    required this.language,
    this.compact = false,
  });

  final VaultItem item;
  final double ambientValue;
  final AppLanguage language;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final accent = item.type.accentColor;
    final pulseWave = 0.5 + 0.5 * math.sin(ambientValue * 6 * math.pi);
    final activeGlow = item.isPulsing
        ? 0.25 + 0.35 * pulseWave
        : (item.isNewHighlight ? 0.32 : 0.08);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (context, animValue, child) {
        final scale = 0.82 + 0.18 * animValue;
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: animValue.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: Tooltip(
        message: item.tooltip,
        waitDuration: const Duration(milliseconds: 200),
        child: compact
            ? Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: item.isPulsing ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: accent.withValues(
                      alpha: item.isPulsing ? (0.65 + 0.3 * pulseWave) : 0.65,
                    ),
                    width: item.isPulsing || item.isNewHighlight ? 1.4 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.type.icon, size: 12, color: accent),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        item.primaryLabel,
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
                    if (item.isLocked) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.lock_rounded,
                        size: 11,
                        color: AppColors.privateKey,
                      ),
                    ] else if (item.isVerified) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified_rounded,
                        size: 11,
                        color: AppColors.commonKey,
                      ),
                    ],
                  ],
                ),
              )
            : Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: item.isPulsing ? 0.18 : 0.11),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: accent.withValues(
                      alpha: item.isPulsing ? (0.65 + 0.3 * pulseWave) : 0.65,
                    ),
                    width: item.isPulsing || item.isNewHighlight ? 1.4 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: activeGlow),
                      blurRadius: item.isPulsing ? 12 : 8,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        item.type.icon,
                        size: 13,
                        color: accent,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.primaryLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.ui(
                              language,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            item.secondaryLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.ui(
                              language,
                              fontSize: 9.5,
                              color: item.isVerified
                                  ? AppColors.commonKey
                                  : AppColors.textSecondary,
                              fontWeight: item.isVerified
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (item.isLocked)
                      const Icon(
                        Icons.lock_rounded,
                        size: 14,
                        color: AppColors.privateKey,
                      )
                    else if (item.isVerified)
                      const Icon(
                        Icons.verified_rounded,
                        size: 14,
                        color: AppColors.commonKey,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
