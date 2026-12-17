import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/simulation_step.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';

/// Displays the Eavesdropper / Hacker sniffer card connected to the wire tap,
/// showing exactly what an attacker can read (or fails to read) at each step.
class HackerOverlay extends StatelessWidget {
  const HackerOverlay({
    super.key,
    required this.stepNumber,
    required this.stepProgress,
    required this.ambientValue,
    required this.inspection,
    required this.language,
    this.compact = false,
  });

  final int stepNumber;
  final double stepProgress;
  final double ambientValue;
  final HackerInspection inspection;
  final AppLanguage language;
  final bool compact;

  static const List<String> _gibberishCycle = [
    '***###@@@  x8#k2!pQ',
    'q3&W7*nR  ***###@@@',
    'm9\$vL4@z  !#9x@K2p',
  ];

  @override
  Widget build(BuildContext context) {
    final isTriggered = inspection.isActiveAt(stepProgress);
    final severityColor =
        isTriggered ? inspection.severity.color : AppColors.textSecondary;
    final pulse = 0.5 + 0.5 * math.sin(ambientValue * 6 * math.pi);

    final bool isDangerAlert =
        isTriggered && inspection.severity == HackerSeverity.danger;

    String displayedPayload = inspection.interceptedPayload.resolve(language);
    if (stepNumber == 7) {
      final idx = ((ambientValue * 9).floor()) % _gibberishCycle.length;
      displayedPayload = _gibberishCycle[idx];
    } else if (!isTriggered) {
      displayedPayload = AppStrings.hackerWaitingPayload.resolve(language);
    }

    // Subtle horizontal shake tied to stepProgress (freezes when paused).
    double shakeDx = 0;
    if (stepNumber == 5 && isTriggered && stepProgress < 0.96) {
      shakeDx = math.sin(stepProgress * 36 * math.pi) * (compact ? 2.5 : 3.5);
    }

    return Transform.translate(
      offset: Offset(shakeDx, 0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 11,
          vertical: compact ? 7 : 9,
        ),
        decoration: BoxDecoration(
          color: isDangerAlert
              ? AppColors.danger.withValues(alpha: 0.14 + 0.08 * pulse)
              : AppColors.surface.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(compact ? 12 : 14),
          border: Border.all(
            color: isDangerAlert
                ? AppColors.danger.withValues(alpha: 0.7 + 0.3 * pulse)
                : severityColor.withValues(alpha: 0.6),
            width: isDangerAlert ? 1.7 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: severityColor.withValues(
                alpha: isDangerAlert ? (0.24 + 0.18 * pulse) : 0.12,
              ),
              blurRadius: isDangerAlert ? 18 : 10,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: compact ? 22 : 26,
                  height: compact ? 22 : 26,
                  decoration: BoxDecoration(
                    color: severityColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(
                    isDangerAlert
                        ? Icons.visibility_rounded
                        : (inspection.severity == HackerSeverity.blocked &&
                                isTriggered
                            ? Icons.visibility_off_rounded
                            : Icons.remove_red_eye_outlined),
                    size: compact ? 13 : 16,
                    color: severityColor,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  flex: 3,
                  child: Text(
                    AppStrings.hackerTitle.resolve(language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.ui(
                      language,
                      fontSize: compact ? 10 : 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  flex: 3,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 5 : 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: severityColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: severityColor.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Text(
                      isTriggered
                          ? inspection.statusBadge.resolve(language)
                          : AppStrings.hackerWaitingBadge.resolve(language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.ui(
                        language,
                        fontSize: compact ? 8.5 : 9.5,
                        fontWeight: FontWeight.w700,
                        color: severityColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 5 : 6),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 7 : 9,
                vertical: compact ? 4 : 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceDeep,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: severityColor.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isDangerAlert
                        ? Icons.warning_amber_rounded
                        : (stepNumber == 5 && isTriggered
                            ? Icons.lock_rounded
                            : Icons.terminal_rounded),
                    size: compact ? 12 : 14,
                    color: severityColor,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      displayedPayload,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (stepNumber == 1 || stepNumber == 7) && isTriggered
                          ? AppFonts.mono(
                              fontSize: compact ? 10 : 11,
                              fontWeight: FontWeight.w700,
                              color: severityColor,
                            )
                          : AppFonts.ui(
                              language,
                              fontSize: compact ? 9.5 : 10.5,
                              fontWeight: FontWeight.w700,
                              color: isTriggered
                                  ? severityColor
                                  : AppColors.textSecondary,
                            ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: compact ? 3 : 4),
            Text(
              isTriggered
                  ? inspection.headline.resolve(language)
                  : AppStrings.hackerWaitingHeadline.resolve(language),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.ui(
                language,
                fontSize: compact ? 9.5 : 10.5,
                fontWeight: FontWeight.w700,
                color: isTriggered ? severityColor : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
