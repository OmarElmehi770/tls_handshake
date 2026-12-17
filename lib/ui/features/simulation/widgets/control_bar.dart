import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/simulation_step.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';
import 'package:tls_handshake/ui/features/simulation/controller/simulation_controller.dart';

/// Bottom navigation bar containing clickable step pills (1..7), playback
/// controls, and speed selector. Uses a slim 2-row icon bar on mobile (`< 600px`).
class ControlBar extends StatelessWidget {
  const ControlBar({
    super.key,
    required this.controller,
  });

  final SimulationController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final isWide = constraints.maxWidth >= 1060;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 10 : 14,
            vertical: isMobile ? 7 : 10,
          ),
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
          child: isMobile
              ? _MobileTwoRowControls(controller: controller)
              : isWide
                  ? Row(
                      children: [
                        Flexible(
                          child: _ActionButtonsRow(controller: controller),
                        ),
                        const SizedBox(width: 12),
                        _StepPillsRow(controller: controller),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: _StepPillsRow(controller: controller),
                        ),
                        const SizedBox(height: 8),
                        Center(child: _ActionButtonsRow(controller: controller)),
                      ],
                    ),
        );
      },
    );
  }
}

class _MobileTwoRowControls extends StatelessWidget {
  const _MobileTwoRowControls({required this.controller});

  final SimulationController controller;

  void _cycleSpeed() {
    const options = SimulationController.speedOptions;
    final idx = options.indexOf(controller.playbackSpeed);
    final next = options[(idx + 1) % options.length];
    controller.setPlaybackSpeed(next);
  }

  @override
  Widget build(BuildContext context) {
    final language = controller.language;
    final isPaused = controller.isPaused;
    final isAuto = controller.isAutoPlaying;
    final speedLabel = controller.playbackSpeed == 1.0
        ? '1x'
        : '${controller.playbackSpeed}x';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Row 1: All 7 compact step pills on one clean line
        FittedBox(
          fit: BoxFit.scaleDown,
          child: _StepPillsRow(controller: controller, compact: true),
        ),
        const SizedBox(height: 6),

        // Row 2: Compact icon actions + Auto + Speed cycler chip
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MobileIconBtn(
                  icon: Icons.arrow_back_rounded,
                  tooltip: AppStrings.previousBtn.resolve(language),
                  onTap: controller.canGoPrevious
                      ? controller.previousStep
                      : null,
                  color: AppColors.textPrimary,
                  borderColor: AppColors.border,
                ),
                const SizedBox(width: 5),
                _MobileIconBtn(
                  icon: Icons.replay_rounded,
                  tooltip: AppStrings.replayBtn.resolve(language),
                  onTap: controller.replayStep,
                  color: AppColors.publicKey,
                  borderColor: AppColors.publicKey.withValues(alpha: 0.55),
                ),
                const SizedBox(width: 5),
                _MobileIconBtn(
                  icon:
                      isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  tooltip: isPaused
                      ? AppStrings.resumeBtn.resolve(language)
                      : AppStrings.pauseBtn.resolve(language),
                  onTap: controller.togglePause,
                  color:
                      isPaused ? AppColors.surfaceDeep : AppColors.textPrimary,
                  backgroundColor: isPaused
                      ? AppColors.privateKey
                      : AppColors.surfaceElevated,
                  borderColor:
                      isPaused ? AppColors.privateKey : AppColors.border,
                ),
                const SizedBox(width: 5),
                _MobileIconBtn(
                  icon: Icons.arrow_forward_rounded,
                  tooltip: AppStrings.nextBtn.resolve(language),
                  onTap: controller.canGoNext ? controller.nextStep : null,
                  color: controller.canGoNext
                      ? AppColors.surfaceDeep
                      : AppColors.textSecondary,
                  backgroundColor: controller.canGoNext
                      ? AppColors.publicKey
                      : AppColors.surfaceElevated,
                  borderColor: controller.canGoNext
                      ? AppColors.publicKey
                      : AppColors.border.withValues(alpha: 0.35),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: controller.toggleAutoPlay,
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: isAuto
                          ? AppColors.commonKey.withValues(alpha: 0.2)
                          : AppColors.surfaceDeep,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: isAuto ? AppColors.commonKey : AppColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isAuto
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_fill_rounded,
                          size: 15,
                          color: isAuto
                              ? AppColors.commonKey
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AppStrings.autoShortLabel.resolve(language),
                          style: AppFonts.ui(
                            language,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isAuto
                                ? AppColors.commonKey
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Tooltip(
                  message: AppStrings.speedLabel.resolve(language),
                  child: InkWell(
                    onTap: _cycleSpeed,
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceDeep,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: AppColors.publicKey.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          speedLabel,
                          style: AppFonts.mono(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.publicKey,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _MobileIconBtn extends StatelessWidget {
  const _MobileIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.color,
    required this.borderColor,
    this.backgroundColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          width: 34,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: backgroundColor ?? AppColors.surfaceDeep,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: enabled
                  ? borderColor
                  : AppColors.border.withValues(alpha: 0.3),
            ),
          ),
          child: Icon(
            icon,
            size: 17,
            color: enabled ? color : AppColors.textSecondary.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}

class _StepPillsRow extends StatelessWidget {
  const _StepPillsRow({
    required this.controller,
    this.compact = false,
  });

  final SimulationController controller;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < controller.steps.length; i++) ...[
          if (i > 0)
            Container(
              width: compact ? 6 : 10,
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
            compact: compact,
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
    this.compact = false,
  });

  final SimulationStep step;
  final AppLanguage language;
  final bool isActive;
  final bool isCompleted;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final accent = step.stage.accentColor;
    final double h = compact ? 27 : 32;
    final double w = compact ? (isActive ? 34 : 27) : (isActive ? 40 : 32);

    return Tooltip(
      message: '${step.stepNumber}. ${step.shortLabel.resolve(language)}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: w,
          height: h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive
                ? accent
                : (isCompleted
                    ? accent.withValues(alpha: 0.18)
                    : AppColors.surfaceDeep),
            borderRadius: BorderRadius.circular(compact ? 8 : 10),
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
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: Text(
            '${step.stepNumber}',
            style: AppFonts.mono(
              fontSize: compact ? 11.5 : 12.5,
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
