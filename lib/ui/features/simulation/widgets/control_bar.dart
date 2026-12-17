import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/simulation_step.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';
import 'package:tls_handshake/ui/features/simulation/controller/simulation_controller.dart';

/// Bottom navigation bar containing clickable step pills (1..7), playback
/// controls (`Previous`, `Replay`, `Pause/Resume`, `Next`, `Auto-Play`),
/// and a compact `0.5x | 1x | 1.5x` speed selector.
class ControlBar extends StatelessWidget {
  const ControlBar({
    super.key,
    required this.controller,
  });

  final SimulationController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 1060;
          final stepPills = _StepPillsRow(controller: controller);
          final actionButtons = _ActionButtonsRow(controller: controller);

          if (isWide) {
            return Row(
              children: [
                Flexible(child: actionButtons),
                const SizedBox(width: 12),
                stepPills,
              ],
            );
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: stepPills,
              ),
              const SizedBox(height: 8),
              Center(child: actionButtons),
            ],
          );
        },
      ),
    );
  }
}

class _StepPillsRow extends StatelessWidget {
  const _StepPillsRow({required this.controller});

  final SimulationController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < controller.steps.length; i++) ...[
          if (i > 0)
            Container(
              width: 10,
              height: 2,
              color: i <= controller.currentStepIndex
                  ? controller.steps[i].stage.accentColor.withValues(alpha: 0.7)
                  : AppColors.border,
            ),
          _StepPill(
            step: controller.steps[i],
            language: controller.language,
            isActive: i == controller.currentStepIndex,
            isCompleted: i < controller.currentStepIndex,
            onTap: () => controller.goToStep(i),
          ),
        ],
      ],
    );
  }
}

class _StepPill extends StatelessWidget {
  const _StepPill({
    required this.step,
    required this.language,
    required this.isActive,
    required this.isCompleted,
    required this.onTap,
  });

  final SimulationStep step;
  final AppLanguage language;
  final bool isActive;
  final bool isCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = step.stage.accentColor;

    return Tooltip(
      message: '${step.stepNumber}. ${step.shortLabel.resolve(language)}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: isActive ? 40 : 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive
                ? accent
                : (isCompleted
                    ? accent.withValues(alpha: 0.18)
                    : AppColors.surfaceDeep),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive
                  ? accent
                  : (isCompleted
                      ? accent.withValues(alpha: 0.65)
                      : AppColors.border),
              width: isActive ? 1.8 : 1.1,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.42),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Text(
            '${step.stepNumber}',
            style: AppFonts.mono(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: isActive
                  ? AppColors.surfaceDeep
                  : (isCompleted ? accent : AppColors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButtonsRow extends StatelessWidget {
  const _ActionButtonsRow({required this.controller});

  final SimulationController controller;

  @override
  Widget build(BuildContext context) {
    final language = controller.language;
    final isAuto = controller.isAutoPlaying;
    final isPaused = controller.isPaused;

    return Wrap(
      spacing: 7,
      runSpacing: 7,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: controller.canGoPrevious ? controller.previousStep : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            side: BorderSide(
              color: controller.canGoPrevious
                  ? AppColors.border
                  : AppColors.border.withValues(alpha: 0.35),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          icon: const Icon(Icons.arrow_back_rounded, size: 16),
          label: Text(
            AppStrings.previousBtn.resolve(language),
            style: AppFonts.ui(
              language,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: controller.replayStep,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.publicKey,
            side: BorderSide(
              color: AppColors.publicKey.withValues(alpha: 0.55),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          icon: const Icon(Icons.replay_rounded, size: 16),
          label: Text(
            AppStrings.replayBtn.resolve(language),
            style: AppFonts.ui(
              language,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        // Prominent Global Pause / Resume button
        FilledButton.icon(
          onPressed: controller.togglePause,
          style: FilledButton.styleFrom(
            backgroundColor: isPaused
                ? AppColors.privateKey
                : AppColors.surfaceElevated,
            foregroundColor:
                isPaused ? AppColors.surfaceDeep : AppColors.textPrimary,
            side: BorderSide(
              color: isPaused ? AppColors.privateKey : AppColors.border,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          icon: Icon(
            isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            size: 18,
          ),
          label: Text(
            isPaused
                ? AppStrings.resumeBtn.resolve(language)
                : AppStrings.pauseBtn.resolve(language),
            style: AppFonts.ui(
              language,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isPaused ? AppColors.surfaceDeep : AppColors.textPrimary,
            ),
          ),
        ),

        FilledButton.icon(
          onPressed: controller.canGoNext ? controller.nextStep : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.publicKey,
            foregroundColor: AppColors.surfaceDeep,
            disabledBackgroundColor: AppColors.surfaceElevated,
            disabledForegroundColor: AppColors.textSecondary,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          icon: const Icon(Icons.arrow_forward_rounded, size: 16),
          label: Text(
            AppStrings.nextBtn.resolve(language),
            style: AppFonts.ui(
              language,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: controller.canGoNext
                  ? AppColors.surfaceDeep
                  : AppColors.textSecondary,
            ),
          ),
        ),

        // Auto-Play toggle
        InkWell(
          onTap: controller.toggleAutoPlay,
          borderRadius: BorderRadius.circular(11),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isAuto
                  ? AppColors.commonKey.withValues(alpha: 0.2)
                  : AppColors.surfaceDeep,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: isAuto ? AppColors.commonKey : AppColors.border,
                width: isAuto ? 1.5 : 1,
              ),
              boxShadow: isAuto
                  ? [
                      BoxShadow(
                        color: AppColors.commonKey.withValues(alpha: 0.25),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isAuto
                      ? Icons.pause_circle_filled_rounded
                      : Icons.play_circle_fill_rounded,
                  size: 17,
                  color: isAuto ? AppColors.commonKey : AppColors.textSecondary,
                ),
                const SizedBox(width: 5),
                Text(
                  AppStrings.autoPlayLabel.resolve(language),
                  style: AppFonts.ui(
                    language,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isAuto ? AppColors.commonKey : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Compact Speed Selector pill (0.5x | 1x | 1.5x)
        _SpeedSelectorPill(controller: controller),
      ],
    );
  }
}

class _SpeedSelectorPill extends StatelessWidget {
  const _SpeedSelectorPill({required this.controller});

  final SimulationController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final speed in SimulationController.speedOptions)
              _SpeedChip(
                label: speed == 1.0 ? '1x' : '${speed}x',
                isSelected: controller.playbackSpeed == speed,
                onTap: () => controller.setPlaybackSpeed(speed),
              ),
          ],
        ),
      ),
    );
  }
}

class _SpeedChip extends StatelessWidget {
  const _SpeedChip({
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
      borderRadius: BorderRadius.circular(7),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.publicKey.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: isSelected
                ? AppColors.publicKey.withValues(alpha: 0.75)
                : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: AppFonts.mono(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: isSelected ? AppColors.publicKey : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
