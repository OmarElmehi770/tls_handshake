import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/simulation_step.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';

/// Top application header displaying lesson title, color legend, and the
/// AR/EN language toggle pill.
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showLegend = constraints.maxWidth >= 1040;

          return Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: stageColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: stageColor.withValues(alpha: 0.65)),
                ),
                child: Icon(
                  currentStep.stepNumber == 1
                      ? Icons.no_encryption_rounded
                      : Icons.https_rounded,
                  size: 20,
                  color: stageColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.appTitle.resolve(language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.ui(
                        language,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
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
                        fontSize: 11,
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
              const SizedBox(width: 10),
              _LanguageSwitcher(
                language: language,
                onChanged: onLanguageChanged,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LanguageSwitcher extends StatelessWidget {
  const _LanguageSwitcher({
    required this.language,
    required this.onChanged,
  });

  final AppLanguage language;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(11),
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
            ),
            const SizedBox(width: 3),
            _LanguageSegment(
              label: 'EN',
              isSelected: language.isEnglish,
              onTap: () => onChanged(AppLanguage.en),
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
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.publicKey.withValues(alpha: 0.22)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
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
            fontSize: 11.5,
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
