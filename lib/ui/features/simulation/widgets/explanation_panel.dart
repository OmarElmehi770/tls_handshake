import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/simulation_step.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';

/// Classroom-friendly side/bottom explanation panel showing the current step's
/// localized narrative, cryptographic method insight, and Hacker wiretap readout.
class ExplanationPanel extends StatelessWidget {
  const ExplanationPanel({
    super.key,
    required this.step,
    required this.stepProgress,
    required this.language,
    required this.onOpenSpeedComparison,
  });

  final SimulationStep step;
  final double stepProgress;
  final AppLanguage language;
  final VoidCallback onOpenSpeedComparison;

  @override
  Widget build(BuildContext context) {
    final stageColor = step.stage.accentColor;
    final methodColor = step.cryptoMethod.color;
    final hacker = step.hackerInspection;
    final hackerActive = hacker.isActiveAt(stepProgress);
    final hackerColor =
        hackerActive ? hacker.severity.color : AppColors.textSecondary;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Step pill + Stage badge
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDeep,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    AppStrings.stepCounter(language, step.stepNumber),
                    style: AppFonts.ui(
                      language,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: stageColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: stageColor.withValues(alpha: 0.65),
                    ),
                  ),
                  child: Text(
                    step.stage.badgeLabel(language),
                    style: AppFonts.ui(
                      language,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: stageColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Step title (pure AR or pure EN)
            Text(
              step.title.resolve(language),
              style: AppFonts.ui(
                language,
                fontSize: 17.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),

            // Security Insight Badge
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: methodColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: methodColor.withValues(alpha: 0.55),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: methodColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      step.cryptoMethod.icon,
                      size: 19,
                      color: methodColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.securityInsightLabel.resolve(language),
                          style: AppFonts.ui(
                            language,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          step.cryptoMethod.title(language),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.ui(
                            language,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: methodColor,
                          ),
                        ),
                        Text(
                          step.cryptoMethod.subtitle(language),
                          style: AppFonts.ui(
                            language,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // What happens
            _SectionCard(
              icon: Icons.play_circle_outline_rounded,
              iconColor: AppColors.publicKey,
              title: AppStrings.whatHappensTitle.resolve(language),
              body: step.whatHappens.resolve(language),
              language: language,
            ),
            const SizedBox(height: 10),

            // Why it matters
            _SectionCard(
              icon: Icons.lightbulb_outline_rounded,
              iconColor: AppColors.privateKey,
              title: AppStrings.whyItMattersTitle.resolve(language),
              body: step.whyItMatters.resolve(language),
              language: language,
            ),

            if (step.goldenRule != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: stageColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: stageColor.withValues(alpha: 0.65),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.stars_rounded,
                      size: 18,
                      color: stageColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        step.goldenRule!.resolve(language),
                        style: AppFonts.ui(
                          language,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Hacker / Eavesdropper insight card
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: AppColors.surfaceDeep,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hackerColor.withValues(alpha: 0.55),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.visibility_rounded,
                        size: 16,
                        color: hackerColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          AppStrings.hackerInsightTitle.resolve(language),
                          style: AppFonts.ui(
                            language,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: hackerColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    hacker.detail.resolve(language),
                    style: AppFonts.ui(
                      language,
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),

            if (step.stepNumber == 7) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onOpenSpeedComparison,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.commonKey,
                  foregroundColor: AppColors.surfaceDeep,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.bolt_rounded, size: 19),
                label: Text(
                  AppStrings.step7ComparePanelBtn.resolve(language),
                  style: AppFonts.ui(
                    language,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.surfaceDeep,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
    required this.language,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.ui(
                    language,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            body,
            style: AppFonts.ui(
              language,
              fontSize: 12.5,
              color: AppColors.textSecondary,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
