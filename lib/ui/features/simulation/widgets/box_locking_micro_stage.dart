import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';

/// 4-phase Step 5 visual micro-animation displayed directly beneath the Browser:
/// - Phase 1 (`0.00..0.22`): Common Key is generated inside Browser Vault; box waits empty.
/// - Phase 2 (`0.22..0.42`): Open box + emerald Common Key drops inside.
/// - Phase 3 (`0.42..0.62`): Box closes + cyan Public Key slides in & snaps padlock shut.
/// - Phase 4 (`0.62..1.00`): Locked box launches onto the network wire.
class BoxLockingMicroStage extends StatelessWidget {
  const BoxLockingMicroStage({
    super.key,
    required this.stepProgress,
    required this.language,
    this.compact = false,
  });

  final double stepProgress;
  final AppLanguage language;
  final bool compact;

  int get _activePhase {
    if (stepProgress < 0.22) return 1;
    if (stepProgress < 0.42) return 2;
    if (stepProgress < 0.62) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    final phase = _activePhase;
    final Color borderColor = phase == 3 ? AppColors.publicKey : AppColors.commonKey;

    final String caption = switch (phase) {
      1 => AppStrings.step5Phase1Caption.resolve(language),
      2 => AppStrings.step5Phase2Caption.resolve(language),
      3 => AppStrings.step5Phase3Caption.resolve(language),
      _ => AppStrings.step5Phase4Caption.resolve(language),
    };

    // Lock-snap flash intensity around t = 0.55..0.64.
    final double flashIntensity = (stepProgress >= 0.55 && stepProgress <= 0.65)
        ? math.sin(((stepProgress - 0.55) / 0.10) * math.pi).clamp(0.0, 1.0)
        : 0.0;

    return _MicroStageShell(
      title: AppStrings.step5BoxTitle.resolve(language),
      headerIcon: switch (phase) {
        1 => Icons.auto_awesome_rounded,
        2 => Icons.inventory_2_outlined,
        3 => Icons.lock_clock_rounded,
        _ => Icons.send_rounded,
      },
      borderColor: borderColor,
      flashIntensity: flashIntensity,
      totalPhases: 4,
      activePhase: phase,
      phaseColorOverride: phase == 3 ? AppColors.publicKey : AppColors.commonKey,
      caption: caption,
      language: language,
      compact: compact,
      graphicBuilder: (w, h) => _LockingMicroCanvas(
        width: w,
        height: h,
        stepProgress: stepProgress,
        flashIntensity: flashIntensity,
      ),
    );
  }
}

/// 3-phase Step 6 mirror micro-animation displayed directly beneath Web Server:
/// - Phase 1 (`0.00..0.35`): Amber Private Key slides in & unlocks the locked box.
/// - Phase 2 (`0.35..0.70`): Box lid opens & emerald Common Key rises out toward vault.
/// - Phase 3 (`0.70..1.00`): Common Key is saved to Server Vault; both vaults sync pulse.
class BoxUnlockingMicroStage extends StatelessWidget {
  const BoxUnlockingMicroStage({
    super.key,
    required this.stepProgress,
    required this.language,
    this.compact = false,
  });

  final double stepProgress;
  final AppLanguage language;
  final bool compact;

  int get _activePhase {
    if (stepProgress < 0.35) return 1;
    if (stepProgress < 0.70) return 2;
    return 3;
  }

  @override
  Widget build(BuildContext context) {
    final phase = _activePhase;
    final Color borderColor =
        phase == 1 ? AppColors.privateKey : AppColors.commonKey;

    final String caption = switch (phase) {
      1 => AppStrings.step6Phase1Caption.resolve(language),
      2 => AppStrings.step6Phase2Caption.resolve(language),
      _ => AppStrings.step6Phase3Caption.resolve(language),
    };

    // Unlock-snap flash intensity around t = 0.28..0.38.
    final double flashIntensity = (stepProgress >= 0.28 && stepProgress <= 0.38)
        ? math.sin(((stepProgress - 0.28) / 0.10) * math.pi).clamp(0.0, 1.0)
        : 0.0;

    return _MicroStageShell(
      title: AppStrings.step6BoxTitle.resolve(language),
      headerIcon: switch (phase) {
        1 => Icons.vpn_key_rounded,
        2 => Icons.lock_open_rounded,
        _ => Icons.verified_rounded,
      },
      borderColor: borderColor,
      flashIntensity: flashIntensity,
      totalPhases: 3,
      activePhase: phase,
      phaseColorOverride: borderColor,
      caption: caption,
      language: language,
      compact: compact,
      graphicBuilder: (w, h) => _UnlockingMicroCanvas(
        width: w,
        height: h,
        stepProgress: stepProgress,
        flashIntensity: flashIntensity,
      ),
    );
  }
}

class _MicroStageShell extends StatelessWidget {
  const _MicroStageShell({
    required this.title,
    required this.headerIcon,
    required this.borderColor,
    required this.flashIntensity,
    required this.totalPhases,
    required this.activePhase,
    required this.phaseColorOverride,
    required this.caption,
    required this.language,
    required this.compact,
    required this.graphicBuilder,
  });

  final String title;
  final IconData headerIcon;
  final Color borderColor;
  final double flashIntensity;
  final int totalPhases;
  final int activePhase;
  final Color phaseColorOverride;
  final String caption;
  final AppLanguage language;
  final bool compact;
  final Widget Function(double width, double height) graphicBuilder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 6 : 7,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.7 + 0.3 * flashIntensity),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.14 + 0.28 * flashIntensity),
            blurRadius: 14 + 10 * flashIntensity,
            spreadRadius: flashIntensity * 1.5,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(headerIcon, size: 13, color: borderColor),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.ui(
                    language,
                    fontSize: compact ? 10 : 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _PhaseDots(
                totalPhases: totalPhases,
                activePhase: activePhase,
                activeColor: phaseColorOverride,
              ),
            ],
          ),
          SizedBox(height: compact ? 4 : 5),
          SizedBox(
            height: compact ? 50 : 56,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: LayoutBuilder(
                builder: (context, constraints) => graphicBuilder(
                  constraints.maxWidth,
                  constraints.maxHeight,
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 4 : 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
            decoration: BoxDecoration(
              color: AppColors.surfaceDeep,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor.withValues(alpha: 0.4)),
            ),
            child: Text(
              caption,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.ui(
                language,
                fontSize: compact ? 9.5 : 10,
                fontWeight: FontWeight.w700,
                color: borderColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseDots extends StatelessWidget {
  const _PhaseDots({
    required this.totalPhases,
    required this.activePhase,
    required this.activeColor,
  });

  final int totalPhases;
  final int activePhase;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int p = 1; p <= totalPhases; p++) ...[
            if (p > 1) const SizedBox(width: 3),
            Container(
              width: 15,
              height: 15,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p < activePhase
                    ? AppColors.commonKey.withValues(alpha: 0.25)
                    : (p == activePhase ? activeColor : AppColors.surfaceDeep),
                shape: BoxShape.circle,
                border: Border.all(
                  color: p < activePhase
                      ? AppColors.commonKey
                      : (p == activePhase ? activeColor : AppColors.border),
                ),
              ),
              child: Text(
                '$p',
                style: AppFonts.mono(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                  color: p == activePhase
                      ? AppColors.surfaceDeep
                      : (p < activePhase
                          ? AppColors.commonKey
                          : AppColors.textSecondary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LockingMicroCanvas extends StatelessWidget {
  const _LockingMicroCanvas({
    required this.width,
    required this.height,
    required this.stepProgress,
    required this.flashIntensity,
  });

  final double width;
  final double height;
  final double stepProgress;
  final double flashIntensity;

  @override
  Widget build(BuildContext context) {
    final centerX = width / 2;
    final boxBottom = height - 4.0;
    const double boxW = 46.0;
    const double boxH = 30.0;
    final boxTop = boxBottom - boxH;
    final boxCenterY = boxTop + boxH / 2;

    // Phase 1 (0.00..0.22): empty waiting open box; Phase 2 (0.22..0.42): open box;
    // Phase 3 (0.42..0.49): flaps swing shut.
    final double lidOpenFactor = stepProgress < 0.42
        ? 1.0
        : (stepProgress < 0.49
            ? 1.0 - ((stepProgress - 0.42) / 0.07).clamp(0.0, 1.0)
            : 0.0);

    // Phase 1 sparkle while Common Key is created inside Browser Vault above.
    final double sparklePulse = stepProgress < 0.22
        ? (0.55 + 0.45 * math.sin(stepProgress * 22 * math.pi))
        : 0.0;

    // Phase 2 (0.22..0.42): Common Key drops smoothly into the open box.
    final double dropT = Curves.easeOutCubic
        .transform(((stepProgress - 0.22) / 0.17).clamp(0.0, 1.0));
    final double keyY = -2.0 + (boxCenterY - 8.0) * dropT;
    final double keyOpacity = stepProgress < 0.22
        ? 0.0
        : (stepProgress < 0.43
            ? 1.0
            : (1.0 - ((stepProgress - 0.43) / 0.06).clamp(0.0, 1.0)));

    // Phase 3 (0.46..0.61): Cyan Public Key slides in & snaps padlock shut.
    final double pubSlideT = Curves.easeOutCubic
        .transform(((stepProgress - 0.46) / 0.11).clamp(0.0, 1.0));
    final double pubKeyStartX = math.max(12.0, centerX - 78.0);
    final double pubKeyEndX = centerX - 24.0;
    final double pubKeyX = pubKeyStartX + (pubKeyEndX - pubKeyStartX) * pubSlideT;
    final double pubKeyOpacity = (stepProgress >= 0.45 && stepProgress < 0.62)
        ? (stepProgress < 0.58
            ? 1.0
            : 1.0 - ((stepProgress - 0.58) / 0.04).clamp(0.0, 1.0))
        : 0.0;
    final double pubKeyTilt = (stepProgress >= 0.54 && stepProgress < 0.60)
        ? math.sin(((stepProgress - 0.54) / 0.06) * math.pi) * 0.45
        : 0.0;

    // Padlock snaps shut at 0.56+.
    final bool isPadlockVisible = stepProgress >= 0.56;
    final double lockPopT = isPadlockVisible
        ? Curves.easeOutBack
            .transform(((stepProgress - 0.56) / 0.06).clamp(0.0, 1.0))
        : 0.0;

    // Phase 4 (0.62..1.00): Launch arrow indicator.
    final double launchT = stepProgress >= 0.62
        ? Curves.easeOut.transform(((stepProgress - 0.62) / 0.14).clamp(0.0, 1.0))
        : 0.0;

    final Color boxStrokeColor = stepProgress < 0.22
        ? AppColors.commonKey.withValues(alpha: 0.55)
        : (isPadlockVisible ? AppColors.publicKey : AppColors.commonKey)
            .withValues(alpha: (0.95 - launchT * 0.2).clamp(0.45, 1.0));

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _LockingBoxPainter(
                boxRect: Rect.fromCenter(
                  center: Offset(centerX, boxCenterY),
                  width: boxW,
                  height: boxH,
                ),
                lidOpenFactor: lidOpenFactor,
                strokeColor: boxStrokeColor,
                flashColor: AppColors.publicKey,
                flashIntensity: flashIntensity,
              ),
            ),
          ),

          // Phase 1: Empty box waiting indicator while Common Key pops in Vault
          if (stepProgress < 0.22)
            Positioned(
              left: centerX - 10,
              top: boxCenterY - 10,
              child: Opacity(
                opacity: sparklePulse,
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 20,
                  color: AppColors.commonKey,
                ),
              ),
            ),

          // Phase 2: Dropping emerald Common Key
          if (keyOpacity > 0.01)
            Positioned(
              left: centerX - 11,
              top: keyY,
              child: Opacity(
                opacity: keyOpacity,
                child: _KeyChip(color: AppColors.commonKey),
              ),
            ),

          // Phase 3: Sliding cyan Server Public Key
          if (pubKeyOpacity > 0.01)
            Positioned(
              left: pubKeyX - 12,
              top: boxCenterY - 12,
              child: Opacity(
                opacity: pubKeyOpacity,
                child: Transform.rotate(
                  angle: pubKeyTilt,
                  child: _KeyChip(color: AppColors.publicKey, size: 24),
                ),
              ),
            ),

          // Snapped glowing padlock
          if (isPadlockVisible)
            Positioned(
              left: centerX - 11,
              top: boxCenterY - 11,
              child: Transform.scale(
                scale: (0.4 + 0.6 * lockPopT).clamp(0.4, 1.15),
                child: _PadlockChip(
                  icon: Icons.lock_rounded,
                  color: stepProgress >= 0.62
                      ? AppColors.commonKey
                      : AppColors.publicKey,
                ),
              ),
            ),

          // Phase 4: Launch arrow indicator
          if (launchT > 0.05)
            Positioned(
              left: centerX + 30,
              top: boxCenterY - 9,
              child: Opacity(
                opacity: launchT,
                child: const Icon(
                  Icons.double_arrow_rounded,
                  size: 18,
                  color: AppColors.commonKey,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _UnlockingMicroCanvas extends StatelessWidget {
  const _UnlockingMicroCanvas({
    required this.width,
    required this.height,
    required this.stepProgress,
    required this.flashIntensity,
  });

  final double width;
  final double height;
  final double stepProgress;
  final double flashIntensity;

  @override
  Widget build(BuildContext context) {
    final centerX = width / 2;
    final boxBottom = height - 4.0;
    const double boxW = 46.0;
    const double boxH = 30.0;
    final boxTop = boxBottom - boxH;
    final boxCenterY = boxTop + boxH / 2;

    // Phase 1 (0.00..0.35): Closed locked box; Phase 2 (0.35..0.46): lid opens.
    final double lidOpenFactor = stepProgress < 0.35
        ? 0.0
        : (stepProgress < 0.46
            ? ((stepProgress - 0.35) / 0.11).clamp(0.0, 1.0)
            : 1.0);

    // Phase 1 (0.05..0.34): Amber Private Key slides in, turns, and unlocks padlock.
    final double privSlideT = Curves.easeOutCubic
        .transform(((stepProgress - 0.05) / 0.18).clamp(0.0, 1.0));
    final double privKeyStartX = math.max(12.0, centerX - 78.0);
    final double privKeyEndX = centerX - 24.0;
    final double privKeyX =
        privKeyStartX + (privKeyEndX - privKeyStartX) * privSlideT;
    final double privKeyOpacity = stepProgress < 0.36
        ? (stepProgress < 0.31
            ? 1.0
            : 1.0 - ((stepProgress - 0.31) / 0.05).clamp(0.0, 1.0))
        : 0.0;
    final double privKeyTilt = (stepProgress >= 0.22 && stepProgress < 0.30)
        ? math.sin(((stepProgress - 0.22) / 0.08) * math.pi) * 0.45
        : 0.0;

    final bool isUnlocked = stepProgress >= 0.29;
    final double padlockOpacity = stepProgress < 0.37
        ? 1.0
        : (1.0 - ((stepProgress - 0.37) / 0.06).clamp(0.0, 1.0));

    // Phase 2 (0.39..0.70): Emerald Common Key rises out of open box toward Server Vault.
    final double riseT = Curves.easeOutCubic
        .transform(((stepProgress - 0.43) / 0.24).clamp(0.0, 1.0));
    final double commonKeyY = (boxCenterY - 8.0) - (boxCenterY - 6.0) * riseT;
    final double commonKeyOpacity = stepProgress < 0.39
        ? 0.0
        : (stepProgress < 0.66
            ? ((stepProgress - 0.39) / 0.06).clamp(0.0, 1.0)
            : (1.0 - ((stepProgress - 0.66) / 0.06).clamp(0.0, 1.0)));

    // Phase 3 (0.70..1.00): Verified saved state.
    final double savedT = stepProgress >= 0.70
        ? Curves.easeOutBack
            .transform(((stepProgress - 0.70) / 0.12).clamp(0.0, 1.0))
        : 0.0;

    final Color boxStrokeColor = stepProgress < 0.29
        ? AppColors.privateKey
        : AppColors.commonKey;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _LockingBoxPainter(
                boxRect: Rect.fromCenter(
                  center: Offset(centerX, boxCenterY),
                  width: boxW,
                  height: boxH,
                ),
                lidOpenFactor: lidOpenFactor,
                strokeColor: boxStrokeColor,
                flashColor: AppColors.privateKey,
                flashIntensity: flashIntensity,
              ),
            ),
          ),

          // Phase 1: Sliding amber Server Private Key
          if (privKeyOpacity > 0.01)
            Positioned(
              left: privKeyX - 12,
              top: boxCenterY - 12,
              child: Opacity(
                opacity: privKeyOpacity,
                child: Transform.rotate(
                  angle: privKeyTilt,
                  child: _KeyChip(color: AppColors.privateKey, size: 24),
                ),
              ),
            ),

          // Padlock transitioning from locked (amber) -> unlocked (emerald)
          if (padlockOpacity > 0.01)
            Positioned(
              left: centerX - 11,
              top: boxCenterY - 11,
              child: Opacity(
                opacity: padlockOpacity,
                child: _PadlockChip(
                  icon: isUnlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                  color: isUnlocked ? AppColors.commonKey : AppColors.privateKey,
                ),
              ),
            ),

          // Phase 2: Rising emerald Common Key
          if (commonKeyOpacity > 0.01)
            Positioned(
              left: centerX - 11,
              top: commonKeyY,
              child: Opacity(
                opacity: commonKeyOpacity,
                child: _KeyChip(color: AppColors.commonKey),
              ),
            ),

          // Phase 3: Saved checkmark in Server Vault
          if (savedT > 0.01)
            Positioned(
              left: centerX - 11,
              top: boxCenterY - 11,
              child: Transform.scale(
                scale: savedT.clamp(0.4, 1.1),
                child: _PadlockChip(
                  icon: Icons.verified_rounded,
                  color: AppColors.commonKey,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KeyChip extends StatelessWidget {
  const _KeyChip({required this.color, this.size = 22});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.22),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.3),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 8,
          ),
        ],
      ),
      child: Icon(
        Icons.vpn_key_rounded,
        size: size * 0.58,
        color: color,
      ),
    );
  }
}

class _PadlockChip extends StatelessWidget {
  const _PadlockChip({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep.withValues(alpha: 0.92),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.4),
      ),
      child: Icon(icon, size: 13, color: color),
    );
  }
}

class _LockingBoxPainter extends CustomPainter {
  const _LockingBoxPainter({
    required this.boxRect,
    required this.lidOpenFactor,
    required this.strokeColor,
    required this.flashColor,
    required this.flashIntensity,
  });

  final Rect boxRect;
  final double lidOpenFactor;
  final Color strokeColor;
  final Color flashColor;
  final double flashIntensity;

  @override
  void paint(Canvas canvas, Size size) {
    if (flashIntensity > 0.02) {
      canvas.drawCircle(
        boxRect.center,
        22 + 16 * flashIntensity,
        Paint()
          ..color = flashColor.withValues(alpha: 0.45 * flashIntensity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(boxRect, const Radius.circular(6)),
      Paint()
        ..color = strokeColor.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    final rrect = RRect.fromRectAndRadius(boxRect, const Radius.circular(6));
    canvas.drawRRect(
      rrect,
      Paint()..color = AppColors.surfaceElevated.withValues(alpha: 0.92),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    final double flapLen = boxRect.width * 0.48;
    final double angle = lidOpenFactor * (math.pi * 0.34);

    final leftPivot = boxRect.topLeft;
    final leftTip = Offset(
      leftPivot.dx + flapLen * math.cos(-angle),
      leftPivot.dy + flapLen * math.sin(-angle),
    );

    final rightPivot = boxRect.topRight;
    final rightTip = Offset(
      rightPivot.dx - flapLen * math.cos(-angle),
      rightPivot.dy + flapLen * math.sin(-angle),
    );

    final flapPaint = Paint()
      ..color = strokeColor
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(leftPivot, leftTip, flapPaint);
    canvas.drawLine(rightPivot, rightTip, flapPaint);
  }

  @override
  bool shouldRepaint(covariant _LockingBoxPainter oldDelegate) {
    return oldDelegate.boxRect != boxRect ||
        oldDelegate.lidOpenFactor != lidOpenFactor ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.flashColor != flashColor ||
        oldDelegate.flashIntensity != flashIntensity;
  }
}
