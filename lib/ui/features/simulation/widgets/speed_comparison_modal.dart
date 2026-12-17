import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';

/// Interactive educational modal comparing Symmetric Common Key speed against
/// Asymmetric Public Key (RSA) speed for bulk data encryption.
class SpeedComparisonModal extends StatefulWidget {
  const SpeedComparisonModal({
    super.key,
    required this.language,
  });

  final AppLanguage language;

  @override
  State<SpeedComparisonModal> createState() => _SpeedComparisonModalState();
}

class _SpeedComparisonModalState extends State<SpeedComparisonModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _raceController;

  @override
  void initState() {
    super.initState();
    _raceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..forward();
  }

  @override
  void dispose() {
    _raceController.dispose();
    super.dispose();
  }

  void _replayRace() {
    _raceController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final language = widget.language;

    return Directionality(
      textDirection: language.textDirection,
      child: Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border, width: 1.4),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.commonKey.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: AppColors.commonKey.withValues(alpha: 0.6),
                          ),
                        ),
                        child: const Icon(
                          Icons.speed_rounded,
                          color: AppColors.commonKey,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.modalTitle.resolve(language),
                              style: AppFonts.ui(
                                language,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              AppStrings.modalSubtitle.resolve(language),
                              style: AppFonts.ui(
                                language,
                                fontSize: 11.5,
                                color: AppColors.publicKey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Live animated race bars
                  AnimatedBuilder(
                    animation: _raceController,
                    builder: (context, _) {
                      final commonProgress = Curves.easeOutCubic.transform(
                        (_raceController.value / 0.35).clamp(0.0, 1.0),
                      );
                      final publicProgress =
                          Curves.linear.transform(_raceController.value) * 0.28;

                      return Column(
                        children: [
                          _SpeedBarRow(
                            title:
                                AppStrings.commonKeyBarTitle.resolve(language),
                            badge:
                                AppStrings.commonKeyBarBadge.resolve(language),
                            progress: commonProgress,
                            color: AppColors.commonKey,
                            caption: AppStrings.commonKeyBarCaption
                                .resolve(language),
                            language: language,
                          ),
                          const SizedBox(height: 14),
                          _SpeedBarRow(
                            title:
                                AppStrings.publicKeyBarTitle.resolve(language),
                            badge:
                                AppStrings.publicKeyBarBadge.resolve(language),
                            progress: publicProgress,
                            color: AppColors.publicKey,
                            caption: AppStrings.publicKeyBarCaption
                                .resolve(language),
                            language: language,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceDeep,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.commonKey.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      AppStrings.modalTakeaway.resolve(language),
                      style: AppFonts.ui(
                        language,
                        fontSize: 12.5,
                        color: AppColors.textPrimary,
                        height: 1.55,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _replayRace,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.publicKey,
                          side: BorderSide(
                            color: AppColors.publicKey.withValues(alpha: 0.6),
                          ),
                        ),
                        icon: const Icon(Icons.replay_rounded, size: 17),
                        label: Text(
                          AppStrings.modalReplayBtn.resolve(language),
                          style: AppFonts.ui(
                            language,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.commonKey,
                          foregroundColor: AppColors.surfaceDeep,
                        ),
                        child: Text(
                          AppStrings.modalCloseBtn.resolve(language),
                          style: AppFonts.ui(
                            language,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpeedBarRow extends StatelessWidget {
  const _SpeedBarRow({
    required this.title,
    required this.badge,
    required this.progress,
    required this.color,
    required this.caption,
    required this.language,
  });

  final String title;
  final String badge;
  final double progress;
  final Color color;
  final String caption;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badge,
                  style: AppFonts.ui(
                    language,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: AppColors.surfaceDeep,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            caption,
            style: AppFonts.ui(
              language,
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
