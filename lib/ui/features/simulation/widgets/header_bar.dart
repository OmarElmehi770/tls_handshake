import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/simulation_step.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';

/// Top application header displaying lesson title, color legend (on wide
/// screens), and the AR/EN language toggle pill.
class HeaderBar extends StatelessWidget {
  const HeaderBar({
    super.key,
    required this.currentStep,
    required this.language,
    required this.onLanguageChanged,
  });

  final SimulationStep currentStep;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final stageColor = currentStep.stage.accentColor;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final showLegend = constraints.maxWidth >= 1040;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 10 : 14,
            vertical: isMobile ? 8 : 10,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1.2),
          ),
          child: Row(
            children: [
              Container(
                width: isMobile ? 30 : 36,
                height: isMobile ? 30 : 36,
                decoration: BoxDecoration(
                  color: stageColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(isMobile ? 9 : 11),
                  border: Border.all(color: stageColor.withValues(alpha: 0.65)),
                ),
                child: Icon(
                  currentStep.stepNumber == 1
                      ? Icons.no_encryption_rounded
                      : Icons.https_rounded,
                  size: isMobile ? 17 : 20,
                  color: stageColor,
                ),
              ),
              SizedBox(width: isMobile ? 8 : 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.appTitle.resolve(language),
                      maxLines: isMobile ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.ui(
                        language,
                        fontSize: isMobile ? 13.5 : 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        height: isMobile ? 1.22 : null,
                      ),
                    ),
                    Text(
                      AppStrings.headerSubtitle(
                        language,
                        currentStep.stepNumber,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.ui(
                        language,
                        fontSize: isMobile ? 10 : 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (showLegend) ...[
                const SizedBox(width: 10),
                _ColorLegendRow(language: language),
              ],
              SizedBox(width: isMobile ? 6 : 10),
              _LanguageSwitcher(
                language: language,
                onChanged: onLanguageChanged,
                compact: isMobile,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LanguageSwitcher extends StatelessWidget {
  const _LanguageSwitcher({
    required this.language,
    required this.onChanged,
    this.compact = false,
  });

  final AppLanguage language;
  final ValueChanged<AppLanguage> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 2.5 : 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(compact ? 9 : 11),
        border: Border.all(color: AppColors.border),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageSegment(
              label: 'عربي',
              isSelected: language.isArabic,
              onTap: () => onChanged(AppLanguage.ar),
              compact: compact,
            ),
            SizedBox(width: compact ? 2 : 3),
            _LanguageSegment(
              label: 'EN',
              isSelected: language.isEnglish,
              onTap: () => onChanged(AppLanguage.en),
              compact: compact,
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageSegment extends StatelessWidget {
  const _LanguageSegment({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 10,
          vertical: compact ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.publicKey.withValues(alpha: 0.22)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: isSelected
                ? AppColors.publicKey.withValues(alpha: 0.8)
                : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: AppFonts.ui(
            label == 'عربي' ? AppLanguage.ar : AppLanguage.en,
            fontSize: compact ? 10.5 : 11.5,
            fontWeight: FontWeight.w800,
            color: isSelected ? AppColors.publicKey : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ColorLegendRow extends StatelessWidget {
  const _ColorLegendRow({required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        _LegendChip(
          color: AppColors.publicKey,
          label: AppStrings.legendPublicKey.resolve(language),
          language: language,
        ),
        _LegendChip(
          color: AppColors.privateKey,
          label: AppStrings.legendPrivateKey.resolve(language),
          language: language,
        ),
        _LegendChip(
          color: AppColors.commonKey,
          label: AppStrings.legendCommonKey.resolve(language),
          language: language,
        ),
        _LegendChip(
          color: AppColors.certificate,
          label: AppStrings.legendCaCert.resolve(language),
          language: language,
        ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.color,
    required this.label,
    required this.language,
  });

  final Color color;
  final String label;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppFonts.ui(
              language,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
