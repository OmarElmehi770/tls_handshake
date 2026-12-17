import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';

/// 3-phase Step 5 visual micro-animation displayed directly beneath the Browser
/// node before/as `Enc(Common Key)` launches on the wire:
/// - Phase 1 (`0.00..0.25`): Open box + emerald Common Key drops inside.
/// - Phase 2 (`0.25..0.50`): Box closes + cyan Public Key slides in & snaps padlock shut.
/// - Phase 3 (`0.50..1.00`): Locked box launches onto the network wire.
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
    if (stepProgress < 0.25) return 1;
    if (stepProgress < 0.50) return 2;
    return 3;
  }

  @override
  Widget build(BuildContext context) {
    final phase = _activePhase;
    final Color borderColor = phase == 1
        ? AppColors.commonKey
        : (phase == 2 ? AppColors.publicKey : AppColors.commonKey);

    final String caption = phase == 1
        ? AppStrings.step5Phase1Caption.resolve(language)
        : (phase == 2
            ? AppStrings.step5Phase2Caption.resolve(language)
            : AppStrings.step5Phase3Caption.resolve(language));

    // Lock-snap flash intensity around t = 0.42..0.52.
    final double flashIntensity = (stepProgress >= 0.42 && stepProgress <= 0.54)
        ? math.sin(((stepProgress - 0.42) / 0.12) * math.pi).clamp(0.0, 1.0)
        : 0.0;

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
          // Header strip with 3 phase pills
          Row(
            children: [
              Icon(
                phase == 1
                    ? Icons.inventory_2_outlined
                    : (phase == 2 ? Icons.lock_clock_rounded : Icons.send_rounded),
                size: 13,
                color: borderColor,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  AppStrings.step5BoxTitle.resolve(language),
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
              _PhaseDots(activePhase: phase),
            ],
          ),
          SizedBox(height: compact ? 4 : 5),

          // Vector Graphic Micro-Stage
          SizedBox(
            height: compact ? 50 : 56,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return _MicroStageCanvas(
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    stepProgress: stepProgress,
                    flashIntensity: flashIntensity,
                  );
                },
              ),
            ),
          ),
          SizedBox(height: compact ? 4 : 5),

          // Active Phase Caption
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
  const _PhaseDots({required this.activePhase});

  final int activePhase;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int p = 1; p <= 3; p++) ...[
            if (p > 1) const SizedBox(width: 3),
            Container(
              width: 15,
              height: 15,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p < activePhase
                    ? AppColors.commonKey.withValues(alpha: 0.25)
                    : (p == activePhase
                        ? (p == 2 ? AppColors.publicKey : AppColors.commonKey)
                        : AppColors.surfaceDeep),
                shape: BoxShape.circle,
                border: Border.all(
                  color: p <= activePhase
                      ? (p == 2 && activePhase == 2
                          ? AppColors.publicKey
                          : AppColors.commonKey)
                      : AppColors.border,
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

class _MicroStageCanvas extends StatelessWidget {
  const _MicroStageCanvas({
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

    // Lid opens cleanly in Phase 1 and swings shut during 0.25..0.34.
    final double lidOpenFactor = stepProgress < 0.25
        ? 1.0
        : (stepProgress < 0.34
            ? 1.0 - ((stepProgress - 0.25) / 0.09).clamp(0.0, 1.0)
            : 0.0);

    // Phase 1: Common Key drops smoothly into the open box (0.0 -> 0.24).
    final double dropT =
        Curves.easeOutCubic.transform((stepProgress / 0.22).clamp(0.0, 1.0));
    final double keyY = -2.0 + (boxCenterY - 8.0) * dropT;
    final double keyOpacity = stepProgress < 0.26
        ? 1.0
        : (1.0 - ((stepProgress - 0.26) / 0.07).clamp(0.0, 1.0));

    // Phase 2: Public Key slides in from left (0.28 -> 0.43), turns, fades after lock.
    final double pubSlideT = Curves.easeOutCubic
        .transform(((stepProgress - 0.28) / 0.14).clamp(0.0, 1.0));
    final double pubKeyStartX = math.max(12.0, centerX - 78.0);
    final double pubKeyEndX = centerX - 24.0;
    final double pubKeyX = pubKeyStartX + (pubKeyEndX - pubKeyStartX) * pubSlideT;
    final double pubKeyOpacity = (stepProgress >= 0.26 && stepProgress < 0.50)
        ? (stepProgress < 0.45
            ? 1.0
            : 1.0 - ((stepProgress - 0.45) / 0.05).clamp(0.0, 1.0))
        : 0.0;
    final double pubKeyTilt = (stepProgress >= 0.41 && stepProgress < 0.48)
        ? math.sin(((stepProgress - 0.41) / 0.07) * math.pi) * 0.45
        : 0.0;

    // Padlock snaps shut onto the closed box at 0.42+.
    final bool isPadlockVisible = stepProgress >= 0.42;
    final double lockPopT = isPadlockVisible
        ? Curves.easeOutBack
            .transform(((stepProgress - 0.42) / 0.08).clamp(0.0, 1.0))
        : 0.0;

    // Phase 3: Subtle launch indicator / shift after 0.50.
    final double launchT = stepProgress >= 0.50
        ? Curves.easeOut.transform(((stepProgress - 0.50) / 0.14).clamp(0.0, 1.0))
        : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          // Custom-painted open/closed cryptographic box & lock-snap ring
          Positioned.fill(
            child: CustomPaint(
              painter: _LockingBoxPainter(
                boxRect: Rect.fromCenter(
                  center: Offset(centerX, boxCenterY),
                  width: boxW,
                  height: boxH,
                ),
                lidOpenFactor: lidOpenFactor,
                isLocked: isPadlockVisible,
                flashIntensity: flashIntensity,
                launchFade: launchT * 0.25,
              ),
            ),
          ),

          // Phase 1: Dropping emerald Common Key
          if (keyOpacity > 0.01)
            Positioned(
              left: centerX - 11,
              top: keyY,
              child: Opacity(
                opacity: keyOpacity,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.commonKey.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.commonKey, width: 1.3),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.commonKey.withValues(alpha: 0.4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.vpn_key_rounded,
                    size: 13,
                    color: AppColors.commonKey,
                  ),
                ),
              ),
            ),

          // Phase 2: Sliding cyan Server Public Key
          if (pubKeyOpacity > 0.01)
            Positioned(
              left: pubKeyX - 12,
              top: boxCenterY - 12,
              child: Opacity(
                opacity: pubKeyOpacity,
                child: Transform.rotate(
                  angle: pubKeyTilt,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.publicKey.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.publicKey, width: 1.3),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.publicKey.withValues(alpha: 0.45),
                          blurRadius: 9,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.vpn_key_rounded,
                      size: 14,
                      color: AppColors.publicKey,
                    ),
                  ),
                ),
              ),
            ),

          // Snapped glowing padlock on the box center
          if (isPadlockVisible)
            Positioned(
              left: centerX - 11,
              top: boxCenterY - 11,
              child: Transform.scale(
                scale: (0.4 + 0.6 * lockPopT).clamp(0.4, 1.15),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDeep.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: stepProgress >= 0.50
                          ? AppColors.commonKey
                          : AppColors.publicKey,
                      width: 1.4,
                    ),
                  ),
                  child: Icon(
                    Icons.lock_rounded,
                    size: 13,
                    color: stepProgress >= 0.50
                        ? AppColors.commonKey
                        : AppColors.publicKey,
                  ),
                ),
              ),
            ),

          // Phase 3: Subtle "Sent on wire" badge next to locked box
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

class _LockingBoxPainter extends CustomPainter {
  const _LockingBoxPainter({
    required this.boxRect,
    required this.lidOpenFactor,
    required this.isLocked,
    required this.flashIntensity,
    required this.launchFade,
  });

  final Rect boxRect;
  final double lidOpenFactor;
  final bool isLocked;
  final double flashIntensity;
  final double launchFade;

  @override
  void paint(Canvas canvas, Size size) {
    final Color strokeColor = (isLocked ? AppColors.publicKey : AppColors.commonKey)
        .withValues(alpha: (0.9 - launchFade).clamp(0.4, 1.0));

    // Radial lock-snap flash ring
    if (flashIntensity > 0.02) {
      canvas.drawCircle(
        boxRect.center,
        22 + 16 * flashIntensity,
        Paint()
          ..color = AppColors.publicKey.withValues(alpha: 0.45 * flashIntensity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    // Soft glow behind box
    canvas.drawRRect(
      RRect.fromRectAndRadius(boxRect, const Radius.circular(6)),
      Paint()
        ..color = strokeColor.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // Box base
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

    // Animated left & right top flaps (swing open upward at 55 deg when lidOpenFactor == 1)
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
        oldDelegate.isLocked != isLocked ||
        oldDelegate.flashIntensity != flashIntensity ||
        oldDelegate.launchFade != launchFade;
  }
}
