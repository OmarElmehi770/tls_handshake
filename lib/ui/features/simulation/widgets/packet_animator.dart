import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';

/// Shared geometry for [NetworkPathsPainter] and [PacketAnimator] on desktop/tablet
/// so every animated packet follows the exact wire coordinates drawn on the canvas.
@immutable
class StageGeometry {
  const StageGeometry({
    required this.serverWireAnchor,
    required this.browserWireAnchor,
    required this.caLeftAnchor,
    required this.caRightAnchor,
    required this.browserCaAnchor,
    required this.serverCaAnchor,
    required this.wireMidpoint,
    required this.hackerTapAnchor,
  });

  final Offset serverWireAnchor;
  final Offset browserWireAnchor;
  final Offset caLeftAnchor;
  final Offset caRightAnchor;
  final Offset browserCaAnchor;
  final Offset serverCaAnchor;
  final Offset wireMidpoint;
  final Offset hackerTapAnchor;

  /// Quadratic control point for Browser <-> CA curve.
  Offset get browserToCaControl => Offset(
        (browserCaAnchor.dx + caRightAnchor.dx) * 0.52 + 18,
        (browserCaAnchor.dy + caRightAnchor.dy) * 0.45,
      );

  /// Quadratic control point for Server <-> CA trust curve.
  Offset get serverToCaControl => Offset(
        (serverCaAnchor.dx + caLeftAnchor.dx) * 0.48 - 18,
        (serverCaAnchor.dy + caLeftAnchor.dy) * 0.45,
      );

  /// Evaluates a quadratic Bezier curve at [t] in [0..1].
  static Offset evalQuadratic(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1.0 - t;
    return Offset(
      u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
      u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
    );
  }
}

void _drawDashedPath(
  Canvas canvas,
  Path path, {
  required Color color,
  required double strokeWidth,
  required double dashLength,
  required double gapLength,
  required double phase,
}) {
  final paint = Paint()
    ..color = color
    ..strokeWidth = strokeWidth
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final step = dashLength + gapLength;
  for (final PathMetric metric in path.computeMetrics()) {
    final length = metric.length;
    double start = ((phase % step) + step) % step - step;
    while (start < length) {
      final s = math.max(0.0, start);
      final e = math.min(length, start + dashLength);
      if (e > s) {
        canvas.drawPath(metric.extractPath(s, e), paint);
      }
      start += step;
    }
  }
}

void _drawCometTrail(
  Canvas canvas,
  Offset tail,
  Offset head,
  Color trailColor,
) {
  if ((head - tail).distance <= 2) return;
  final paint = Paint()
    ..shader = LinearGradient(
      colors: [
        trailColor.withValues(alpha: 0.0),
        trailColor.withValues(alpha: 0.85),
      ],
    ).createShader(Rect.fromPoints(tail, head))
    ..strokeWidth = 5
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  canvas.drawLine(tail, head, paint);
}

Color _wireColorForStep(int stepNumber) {
  switch (stepNumber) {
    case 1:
      return AppColors.danger;
    case 2:
      return AppColors.clientHello;
    case 3:
      return AppColors.publicKey;
    case 4:
      return AppColors.border;
    case 5:
      return AppColors.publicKey;
    case 6:
    case 7:
      return AppColors.commonKey;
    default:
      return AppColors.publicKey;
  }
}

/// Draws the animated dashed network wires, CA trust curves, wire-tap drop
/// line, and luminous comet trails behind moving packets (Desktop/Tablet).
class NetworkPathsPainter extends CustomPainter {
  NetworkPathsPainter({
    required this.geometry,
    required this.stepNumber,
    required this.stepProgress,
    required this.ambientValue,
  });

  final StageGeometry geometry;
  final int stepNumber;
  final double stepProgress;
  final double ambientValue;

  @override
  void paint(Canvas canvas, Size size) {
    final mainWireColor = _wireColorForStep(stepNumber);

    // 1. Subtle CA <-> Server trust line.
    final serverCaPath = Path()
      ..moveTo(geometry.serverCaAnchor.dx, geometry.serverCaAnchor.dy)
      ..quadraticBezierTo(
        geometry.serverToCaControl.dx,
        geometry.serverToCaControl.dy,
        geometry.caLeftAnchor.dx,
        geometry.caLeftAnchor.dy,
      );
    _drawDashedPath(
      canvas,
      serverCaPath,
      color: AppColors.certificate.withValues(
        alpha: stepNumber == 3 || stepNumber == 4 ? 0.38 : 0.16,
      ),
      strokeWidth: 1.5,
      dashLength: 6,
      gapLength: 7,
      phase: ambientValue * 78,
    );

    // 2. Browser <-> CA verification curve.
    final browserCaPath = Path()
      ..moveTo(geometry.browserCaAnchor.dx, geometry.browserCaAnchor.dy)
      ..quadraticBezierTo(
        geometry.browserToCaControl.dx,
        geometry.browserToCaControl.dy,
        geometry.caRightAnchor.dx,
        geometry.caRightAnchor.dy,
      );
    final bool isCaActive = stepNumber == 4;
    final Color caWireColor = isCaActive
        ? (stepProgress > 0.62 ? AppColors.commonKey : AppColors.certificate)
        : AppColors.certificate.withValues(alpha: 0.2);

    if (isCaActive) {
      canvas.drawPath(
        browserCaPath,
        Paint()
          ..color = caWireColor.withValues(alpha: 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    _drawDashedPath(
      canvas,
      browserCaPath,
      color: caWireColor.withValues(alpha: isCaActive ? 0.95 : 0.24),
      strokeWidth: isCaActive ? 2.4 : 1.5,
      dashLength: 8,
      gapLength: 6,
      phase: -ambientValue * 96,
    );

    // 3. Main Browser <-> Server wire (dual track in Step 7).
    if (stepNumber == 7) {
      final upperA = geometry.serverWireAnchor.translate(0, -20);
      final upperB = geometry.browserWireAnchor.translate(0, -20);
      final lowerA = geometry.serverWireAnchor.translate(0, 20);
      final lowerB = geometry.browserWireAnchor.translate(0, 20);
      _drawGlowingWire(canvas, upperA, upperB, AppColors.commonKey, 90);
      _drawGlowingWire(canvas, lowerB, lowerA, AppColors.commonKey, 90);
    } else {
      _drawGlowingWire(
        canvas,
        geometry.serverWireAnchor,
        geometry.browserWireAnchor,
        mainWireColor,
        stepNumber == 3 ? 90 : -90,
      );
    }

    // 4. Vertical wire-tap line down to HackerOverlay.
    final tapPath = Path()
      ..moveTo(geometry.wireMidpoint.dx, geometry.wireMidpoint.dy)
      ..lineTo(geometry.hackerTapAnchor.dx, geometry.hackerTapAnchor.dy);
    final tapColor = stepNumber == 1
        ? AppColors.danger.withValues(alpha: 0.78)
        : AppColors.textSecondary.withValues(alpha: 0.42);
    _drawDashedPath(
      canvas,
      tapPath,
      color: tapColor,
      strokeWidth: stepNumber == 1 ? 2.0 : 1.4,
      dashLength: 4,
      gapLength: 4,
      phase: ambientValue * 48,
    );

    // Wire-tap junction dot.
    canvas.drawCircle(
      geometry.wireMidpoint,
      4.5,
      Paint()
        ..color = stepNumber == 1 ? AppColors.danger : AppColors.surfaceElevated,
    );
    canvas.drawCircle(
      geometry.wireMidpoint,
      4.5,
      Paint()
        ..color = stepNumber == 1 ? AppColors.danger : AppColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // 5. Luminous comet trail for the currently flying single packet.
    _drawActiveTrail(canvas);
  }

  void _drawGlowingWire(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color,
    double speed,
  ) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);

    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    _drawDashedPath(
      canvas,
      path,
      color: color.withValues(alpha: 0.88),
      strokeWidth: 2.3,
      dashLength: 9,
      gapLength: 6,
      phase: ambientValue * speed,
    );
  }

  void _drawActiveTrail(Canvas canvas) {
    Offset? head;
    Offset? tail;
    Color trailColor = AppColors.publicKey;

    if (stepNumber == 1 && stepProgress >= 0.05 && stepProgress <= 0.88) {
      final t = ((stepProgress - 0.05) / 0.80).clamp(0.0, 1.0);
      final tTail = (t - 0.14).clamp(0.0, 1.0);
      head = Offset.lerp(
        geometry.browserWireAnchor,
        geometry.serverWireAnchor,
        t,
      );
      tail = Offset.lerp(
        geometry.browserWireAnchor,
        geometry.serverWireAnchor,
        tTail,
      );
      trailColor = AppColors.danger;
    } else if (stepNumber == 2 &&
        stepProgress >= 0.05 &&
        stepProgress <= 0.88) {
      final t = ((stepProgress - 0.05) / 0.80).clamp(0.0, 1.0);
      final tTail = (t - 0.14).clamp(0.0, 1.0);
      head = Offset.lerp(
        geometry.browserWireAnchor,
        geometry.serverWireAnchor,
        t,
      );
      tail = Offset.lerp(
        geometry.browserWireAnchor,
        geometry.serverWireAnchor,
        tTail,
      );
      trailColor = AppColors.clientHello;
    } else if (stepNumber == 3 &&
        stepProgress >= 0.05 &&
        stepProgress <= 0.78) {
      final t = ((stepProgress - 0.05) / 0.70).clamp(0.0, 1.0);
      final tTail = (t - 0.14).clamp(0.0, 1.0);
      head = Offset.lerp(
        geometry.serverWireAnchor,
        geometry.browserWireAnchor,
        t,
      );
      tail = Offset.lerp(
        geometry.serverWireAnchor,
        geometry.browserWireAnchor,
        tTail,
      );
      trailColor = AppColors.publicKey;
    } else if (stepNumber == 4) {
      if (stepProgress <= 0.36) {
        final t = (stepProgress / 0.34).clamp(0.0, 1.0);
        final tTail = (t - 0.18).clamp(0.0, 1.0);
        head = StageGeometry.evalQuadratic(
          geometry.browserCaAnchor,
          geometry.browserToCaControl,
          geometry.caRightAnchor,
          t,
        );
        tail = StageGeometry.evalQuadratic(
          geometry.browserCaAnchor,
          geometry.browserToCaControl,
          geometry.caRightAnchor,
          tTail,
        );
        trailColor = AppColors.certificate;
      } else if (stepProgress >= 0.62 && stepProgress <= 0.90) {
        final t = ((stepProgress - 0.62) / 0.26).clamp(0.0, 1.0);
        final tTail = (t - 0.18).clamp(0.0, 1.0);
        head = StageGeometry.evalQuadratic(
          geometry.caRightAnchor,
          geometry.browserToCaControl,
          geometry.browserCaAnchor,
          t,
        );
        tail = StageGeometry.evalQuadratic(
          geometry.caRightAnchor,
          geometry.browserToCaControl,
          geometry.browserCaAnchor,
          tTail,
        );
        trailColor = AppColors.commonKey;
      }
    } else if (stepNumber == 5 &&
        stepProgress >= 0.62 &&
        stepProgress <= 0.98) {
      final t = ((stepProgress - 0.62) / 0.36).clamp(0.0, 1.0);
      final tTail = (t - 0.15).clamp(0.0, 1.0);
      head = Offset.lerp(
        geometry.browserWireAnchor,
        geometry.serverWireAnchor,
        t,
      );
      tail = Offset.lerp(
        geometry.browserWireAnchor,
        geometry.serverWireAnchor,
        tTail,
      );
      trailColor = AppColors.publicKey;
    }

    if (head != null && tail != null) {
      _drawCometTrail(canvas, tail, head, trailColor);
    }
  }

  @override
  bool shouldRepaint(covariant NetworkPathsPainter oldDelegate) {
    return oldDelegate.stepNumber != stepNumber ||
        oldDelegate.stepProgress != stepProgress ||
        oldDelegate.ambientValue != ambientValue ||
        oldDelegate.geometry != geometry;
  }
}

/// Renders floating animated packets along the active horizontal paths (Desktop).
class PacketAnimator extends StatelessWidget {
  const PacketAnimator({
    super.key,
    required this.geometry,
    required this.stepNumber,
    required this.stepProgress,
    required this.ambientValue,
    required this.language,
  });

  final StageGeometry geometry;
  final int stepNumber;
  final double stepProgress;
  final double ambientValue;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];

    switch (stepNumber) {
      case 1:
        if (stepProgress >= 0.04 && stepProgress <= 0.94) {
          final t = ((stepProgress - 0.05) / 0.80).clamp(0.0, 1.0);
          final pos = Offset.lerp(
            geometry.browserWireAnchor,
            geometry.serverWireAnchor,
            Curves.easeInOut.transform(t),
          )!;
          children.add(
            _positionedPacket(
              pos,
              _PacketBadge(
                icon: Icons.lock_open_rounded,
                label: 'password=1234',
                subLabel: AppStrings.packetHttpSub.resolve(language),
                color: AppColors.danger,
                language: language,
                forceMonoLabel: true,
              ),
            ),
          );
        }
      case 2:
        if (stepProgress >= 0.04 && stepProgress <= 0.94) {
          final t = ((stepProgress - 0.05) / 0.80).clamp(0.0, 1.0);
          final pos = Offset.lerp(
            geometry.browserWireAnchor,
            geometry.serverWireAnchor,
            Curves.easeInOut.transform(t),
          )!;
          children.add(
            _positionedPacket(
              pos,
              _PacketBadge(
                icon: Icons.handshake_rounded,
                label: AppStrings.packetClientHelloTitle.resolve(language),
                subLabel: AppStrings.packetClientHelloSub.resolve(language),
                color: AppColors.clientHello,
                language: language,
              ),
            ),
          );
        }
      case 3:
        if (stepProgress >= 0.04 && stepProgress <= 0.86) {
          final t = ((stepProgress - 0.05) / 0.70).clamp(0.0, 1.0);
          final pos = Offset.lerp(
            geometry.serverWireAnchor,
            geometry.browserWireAnchor,
            Curves.easeInOut.transform(t),
          )!;
          children.add(
            _positionedPacket(
              pos,
              _BundledCertAndKeyPacket(language: language),
            ),
          );
        }
      case 4:
        if (stepProgress <= 0.38) {
          final t = (stepProgress / 0.34).clamp(0.0, 1.0);
          final pos = StageGeometry.evalQuadratic(
            geometry.browserCaAnchor,
            geometry.browserToCaControl,
            geometry.caRightAnchor,
            Curves.easeInOut.transform(t),
          );
          children.add(
            _positionedPacket(
              pos,
              _PacketBadge(
                icon: Icons.policy_rounded,
                label: AppStrings.packetCaQueryTitle.resolve(language),
                subLabel: AppStrings.packetCaQuerySub.resolve(language),
                color: AppColors.certificate,
                language: language,
              ),
            ),
          );
        } else if (stepProgress >= 0.62 && stepProgress <= 0.94) {
          final t = ((stepProgress - 0.62) / 0.26).clamp(0.0, 1.0);
          final pos = StageGeometry.evalQuadratic(
            geometry.caRightAnchor,
            geometry.browserToCaControl,
            geometry.browserCaAnchor,
            Curves.easeInOut.transform(t),
          );
          children.add(
            _positionedPacket(
              pos,
              _PacketBadge(
                icon: Icons.verified_rounded,
                label: AppStrings.packetCaReplyTitle.resolve(language),
                subLabel: AppStrings.packetCaReplySub.resolve(language),
                color: AppColors.commonKey,
                language: language,
              ),
            ),
          );
        }
      case 5:
        if (stepProgress >= 0.62 && stepProgress <= 0.98) {
          final t = ((stepProgress - 0.62) / 0.36).clamp(0.0, 1.0);
          final pos = Offset.lerp(
            geometry.browserWireAnchor,
            geometry.serverWireAnchor,
            Curves.easeInOut.transform(t),
          )!;
          children.add(
            _positionedPacket(
              pos,
              _PacketBadge(
                icon: Icons.lock_rounded,
                label: AppStrings.packetEncBoxTitle.resolve(language),
                subLabel: AppStrings.packetEncBoxSub.resolve(language),
                color: AppColors.publicKey,
                secondaryAccent: AppColors.commonKey,
                language: language,
              ),
            ),
          );
        }
      case 6:
        if (stepProgress >= 0.70) {
          children.add(
            _positionedPacket(
              geometry.wireMidpoint,
              _PacketBadge(
                icon: Icons.sync_lock_rounded,
                label: AppStrings.packetSyncTitle.resolve(language),
                subLabel: AppStrings.packetSyncSub.resolve(language),
                color: AppColors.commonKey,
                language: language,
              ),
            ),
          );
        }
      case 7:
        children.addAll(_buildStep7BiDirectionalPackets());
    }

    return Stack(
      clipBehavior: Clip.none,
      children: children,
    );
  }

  List<Widget> _buildStep7BiDirectionalPackets() {
    const specs = [
      (
        plain: 'login=omar',
        cipher: 'x8#k2!pQ',
        toServer: true,
        offset: 0.0,
      ),
      (
        plain: 'balance=5000',
        cipher: 'm9\$vL4@z',
        toServer: false,
        offset: 0.33,
      ),
      (
        plain: 'order=confirmed',
        cipher: 'q3&W7*nR',
        toServer: true,
        offset: 0.66,
      ),
    ];

    final widgets = <Widget>[];
    for (final spec in specs) {
      final phase = (ambientValue + spec.offset) % 1.0;
      final start = spec.toServer
          ? geometry.browserWireAnchor.translate(0, -20)
          : geometry.serverWireAnchor.translate(0, 20);
      final end = spec.toServer
          ? geometry.serverWireAnchor.translate(0, -20)
          : geometry.browserWireAnchor.translate(0, 20);
      final pos = Offset.lerp(start, end, phase)!;

      final bool isEncryptedOnWire = phase > 0.22 && phase < 0.78;
      widgets.add(
        _positionedPacket(
          pos,
          _PacketBadge(
            icon: isEncryptedOnWire ? Icons.lock_rounded : Icons.vpn_key_rounded,
            label: isEncryptedOnWire ? spec.cipher : spec.plain,
            subLabel: isEncryptedOnWire
                ? AppStrings.packetEncryptedState.resolve(language)
                : AppStrings.packetDecryptedState.resolve(language),
            color: AppColors.commonKey,
            language: language,
            compact: true,
            forceMonoLabel: true,
          ),
        ),
      );
    }
    return widgets;
  }

  Widget _positionedPacket(Offset center, Widget child) {
    return Positioned(
      left: center.dx - 124,
      top: center.dy - 24,
      width: 248,
      height: 48,
      child: IgnorePointer(
        child: Center(child: child),
      ),
    );
  }
}

/// Draws the vertical dashed glowing wire between Web Server (top) and Browser
/// (bottom), horizontal wire tap to Hacker, and vertical comet trails (Mobile).
class MobileVerticalPathsPainter extends CustomPainter {
  MobileVerticalPathsPainter({
    required this.wireX,
    required this.hackerLeft,
    required this.stepNumber,
    required this.stepProgress,
    required this.ambientValue,
  });

  final double wireX;
  final double hackerLeft;
  final int stepNumber;
  final double stepProgress;
  final double ambientValue;

  @override
  void paint(Canvas canvas, Size size) {
    final wireColor = _wireColorForStep(stepNumber);
    final top = const Offset(0, 0);
    final midY = size.height / 2;

    if (stepNumber == 7) {
      final leftTop = Offset(wireX - 18, 0);
      final leftBot = Offset(wireX - 18, size.height);
      final rightTop = Offset(wireX + 18, 0);
      final rightBot = Offset(wireX + 18, size.height);
      _drawVerticalWire(canvas, leftBot, leftTop, AppColors.commonKey, -90);
      _drawVerticalWire(canvas, rightTop, rightBot, AppColors.commonKey, 90);
    } else {
      final start = Offset(wireX, top.dy);
      final end = Offset(wireX, size.height);
      _drawVerticalWire(
        canvas,
        start,
        end,
        wireColor,
        stepNumber == 3 ? 90 : -90,
      );
    }

    // Horizontal wire-tap line from vertical wire midpoint to HackerOverlay.
    final tapPoint = Offset(wireX, midY);
    final tapPath = Path()
      ..moveTo(tapPoint.dx, tapPoint.dy)
      ..lineTo(hackerLeft, midY);
    final tapColor = stepNumber == 1
        ? AppColors.danger.withValues(alpha: 0.78)
        : AppColors.textSecondary.withValues(alpha: 0.45);
    _drawDashedPath(
      canvas,
      tapPath,
      color: tapColor,
      strokeWidth: stepNumber == 1 ? 2.0 : 1.4,
      dashLength: 4,
      gapLength: 4,
      phase: ambientValue * 48,
    );

    canvas.drawCircle(
      tapPoint,
      4.5,
      Paint()
        ..color = stepNumber == 1 ? AppColors.danger : AppColors.surfaceElevated,
    );
    canvas.drawCircle(
      tapPoint,
      4.5,
      Paint()
        ..color = stepNumber == 1 ? AppColors.danger : AppColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Vertical comet trail for single-packet steps.
    final topAnchor = Offset(wireX, 14);
    final bottomAnchor = Offset(wireX, size.height - 14);
    Offset? head;
    Offset? tail;
    Color trailColor = AppColors.publicKey;

    if (stepNumber == 1 && stepProgress >= 0.05 && stepProgress <= 0.88) {
      final t = ((stepProgress - 0.05) / 0.80).clamp(0.0, 1.0);
      final tTail = (t - 0.16).clamp(0.0, 1.0);
      head = Offset.lerp(bottomAnchor, topAnchor, t);
      tail = Offset.lerp(bottomAnchor, topAnchor, tTail);
      trailColor = AppColors.danger;
    } else if (stepNumber == 2 &&
        stepProgress >= 0.05 &&
        stepProgress <= 0.88) {
      final t = ((stepProgress - 0.05) / 0.80).clamp(0.0, 1.0);
      final tTail = (t - 0.16).clamp(0.0, 1.0);
      head = Offset.lerp(bottomAnchor, topAnchor, t);
      tail = Offset.lerp(bottomAnchor, topAnchor, tTail);
      trailColor = AppColors.clientHello;
    } else if (stepNumber == 3 &&
        stepProgress >= 0.05 &&
        stepProgress <= 0.78) {
      final t = ((stepProgress - 0.05) / 0.70).clamp(0.0, 1.0);
      final tTail = (t - 0.16).clamp(0.0, 1.0);
      head = Offset.lerp(topAnchor, bottomAnchor, t);
      tail = Offset.lerp(topAnchor, bottomAnchor, tTail);
      trailColor = AppColors.publicKey;
    } else if (stepNumber == 5 &&
        stepProgress >= 0.62 &&
        stepProgress <= 0.98) {
      final t = ((stepProgress - 0.62) / 0.36).clamp(0.0, 1.0);
      final tTail = (t - 0.16).clamp(0.0, 1.0);
      head = Offset.lerp(bottomAnchor, topAnchor, t);
      tail = Offset.lerp(bottomAnchor, topAnchor, tTail);
      trailColor = AppColors.publicKey;
    }

    if (head != null && tail != null) {
      _drawCometTrail(canvas, tail, head, trailColor);
    }
  }

  void _drawVerticalWire(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color,
    double speed,
  ) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    _drawDashedPath(
      canvas,
      path,
      color: color.withValues(alpha: 0.88),
      strokeWidth: 2.2,
      dashLength: 8,
      gapLength: 6,
      phase: ambientValue * speed,
    );
  }

  @override
  bool shouldRepaint(covariant MobileVerticalPathsPainter oldDelegate) {
    return oldDelegate.wireX != wireX ||
        oldDelegate.hackerLeft != hackerLeft ||
        oldDelegate.stepNumber != stepNumber ||
        oldDelegate.stepProgress != stepProgress ||
        oldDelegate.ambientValue != ambientValue;
  }
}

/// Animates floating packets vertically between Web Server (top) and Browser
/// (bottom) inside the mobile corridor without overlapping [HackerOverlay].
class MobileVerticalPacketAnimator extends StatelessWidget {
  const MobileVerticalPacketAnimator({
    super.key,
    required this.corridorSize,
    required this.wireX,
    required this.hackerLeft,
    required this.stepNumber,
    required this.stepProgress,
    required this.ambientValue,
    required this.language,
  });

  final Size corridorSize;
  final double wireX;
  final double hackerLeft;
  final int stepNumber;
  final double stepProgress;
  final double ambientValue;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final topAnchor = Offset(wireX, 22);
    final bottomAnchor = Offset(wireX, corridorSize.height - 22);
    final midAnchor = Offset(wireX, corridorSize.height / 2);
    final children = <Widget>[];

    switch (stepNumber) {
      case 1:
        if (stepProgress >= 0.04 && stepProgress <= 0.94) {
          final t = ((stepProgress - 0.05) / 0.80).clamp(0.0, 1.0);
          final pos = Offset.lerp(
            bottomAnchor,
            topAnchor,
            Curves.easeInOut.transform(t),
          )!;
          children.add(
            _positionedVerticalPacket(
              pos,
              _PacketBadge(
                icon: Icons.lock_open_rounded,
                label: 'password=1234',
                subLabel: AppStrings.packetHttpSub.resolve(language),
                color: AppColors.danger,
                language: language,
                compact: true,
                forceMonoLabel: true,
              ),
            ),
          );
        }
      case 2:
        if (stepProgress >= 0.04 && stepProgress <= 0.94) {
          final t = ((stepProgress - 0.05) / 0.80).clamp(0.0, 1.0);
          final pos = Offset.lerp(
            bottomAnchor,
            topAnchor,
            Curves.easeInOut.transform(t),
          )!;
          children.add(
            _positionedVerticalPacket(
              pos,
              _PacketBadge(
                icon: Icons.handshake_rounded,
                label: AppStrings.packetClientHelloTitle.resolve(language),
                subLabel: AppStrings.packetClientHelloSub.resolve(language),
                color: AppColors.clientHello,
                language: language,
                compact: true,
              ),
            ),
          );
        }
      case 3:
        if (stepProgress >= 0.04 && stepProgress <= 0.86) {
          final t = ((stepProgress - 0.05) / 0.70).clamp(0.0, 1.0);
          final pos = Offset.lerp(
            topAnchor,
            bottomAnchor,
            Curves.easeInOut.transform(t),
          )!;
          children.add(
            _positionedVerticalPacket(
              pos,
              _BundledCertAndKeyPacket(language: language, compact: true),
            ),
          );
        }
      case 5:
        if (stepProgress >= 0.62 && stepProgress <= 0.98) {
          final t = ((stepProgress - 0.62) / 0.36).clamp(0.0, 1.0);
          final pos = Offset.lerp(
            bottomAnchor,
            topAnchor,
            Curves.easeInOut.transform(t),
          )!;
          children.add(
            _positionedVerticalPacket(
              pos,
              _PacketBadge(
                icon: Icons.lock_rounded,
                label: AppStrings.packetEncBoxTitle.resolve(language),
                subLabel: AppStrings.packetEncBoxSub.resolve(language),
                color: AppColors.publicKey,
                secondaryAccent: AppColors.commonKey,
                language: language,
                compact: true,
              ),
            ),
          );
        }
      case 6:
        if (stepProgress >= 0.70) {
          children.add(
            _positionedVerticalPacket(
              midAnchor,
              _PacketBadge(
                icon: Icons.sync_lock_rounded,
                label: AppStrings.packetSyncTitle.resolve(language),
                subLabel: AppStrings.packetSyncSub.resolve(language),
                color: AppColors.commonKey,
                language: language,
                compact: true,
              ),
            ),
          );
        }
      case 7:
        const specs = [
          (plain: 'login=omar', cipher: 'x8#k2!pQ', toServer: true, offset: 0.0),
          (
            plain: 'balance=5000',
            cipher: 'm9\$vL4@z',
            toServer: false,
            offset: 0.33,
          ),
          (
            plain: 'order=confirmed',
            cipher: 'q3&W7*nR',
            toServer: true,
            offset: 0.66,
          ),
        ];

        for (final spec in specs) {
          final phase = (ambientValue + spec.offset) % 1.0;
          final dx = spec.toServer ? -18.0 : 18.0;
          final start = spec.toServer
              ? bottomAnchor.translate(dx, 0)
              : topAnchor.translate(dx, 0);
          final end = spec.toServer
              ? topAnchor.translate(dx, 0)
              : bottomAnchor.translate(dx, 0);
          final pos = Offset.lerp(start, end, phase)!;
          final isEncryptedOnWire = phase > 0.22 && phase < 0.78;

          children.add(
            _positionedVerticalPacket(
              pos,
              _PacketBadge(
                icon: isEncryptedOnWire
                    ? Icons.lock_rounded
                    : Icons.vpn_key_rounded,
                label: isEncryptedOnWire ? spec.cipher : spec.plain,
                subLabel: isEncryptedOnWire
                    ? AppStrings.packetEncryptedState.resolve(language)
                    : AppStrings.packetDecryptedState.resolve(language),
                color: AppColors.commonKey,
                language: language,
                compact: true,
                forceMonoLabel: true,
              ),
              maxPacketWidth: 118,
            ),
          );
        }
    }

    return Stack(
      clipBehavior: Clip.none,
      children: children,
    );
  }

  Widget _positionedVerticalPacket(
    Offset center,
    Widget child, {
    double maxPacketWidth = 142,
  }) {
    final maxAllowedRight = math.max(maxPacketWidth + 4, hackerLeft - 4);
    final left = (center.dx - maxPacketWidth / 2)
        .clamp(2.0, maxAllowedRight - maxPacketWidth);
    final top = (center.dy - 21).clamp(0.0, corridorSize.height - 42);
    return Positioned(
      left: left,
      top: top,
      width: maxPacketWidth,
      height: 42,
      child: IgnorePointer(
        child: Center(child: child),
      ),
    );
  }
}

/// Full-height Step 4 CA verification overlay on mobile, routing cleanly along
/// the left channel between Browser (bottom) and CA (top).
class MobileCaVerificationOverlay extends StatelessWidget {
  const MobileCaVerificationOverlay({
    super.key,
    required this.stepProgress,
    required this.ambientValue,
    required this.language,
  });

  final double stepProgress;
  final double ambientValue;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final browserAnchor = Offset(24, math.max(120, h - 92));
        final caAnchor = const Offset(24, 34);
        final control = Offset(4, h * 0.48);

        Widget? packetWidget;
        if (stepProgress <= 0.38) {
          final t = (stepProgress / 0.34).clamp(0.0, 1.0);
          final pos = StageGeometry.evalQuadratic(
            browserAnchor,
            control,
            caAnchor,
            Curves.easeInOut.transform(t),
          );
          packetWidget = _positionedCaPacket(
            pos,
            w,
            _PacketBadge(
              icon: Icons.policy_rounded,
              label: AppStrings.packetCaQueryTitle.resolve(language),
              subLabel: AppStrings.packetCaQuerySub.resolve(language),
              color: AppColors.certificate,
              language: language,
              compact: true,
            ),
          );
        } else if (stepProgress >= 0.62 && stepProgress <= 0.94) {
          final t = ((stepProgress - 0.62) / 0.26).clamp(0.0, 1.0);
          final pos = StageGeometry.evalQuadratic(
            caAnchor,
            control,
            browserAnchor,
            Curves.easeInOut.transform(t),
          );
          packetWidget = _positionedCaPacket(
            pos,
            w,
            _PacketBadge(
              icon: Icons.verified_rounded,
              label: AppStrings.packetCaReplyTitle.resolve(language),
              subLabel: AppStrings.packetCaReplySub.resolve(language),
              color: AppColors.commonKey,
              language: language,
              compact: true,
            ),
          );
        }

        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _MobileCaPathPainter(
                  browserAnchor: browserAnchor,
                  control: control,
                  caAnchor: caAnchor,
                  stepProgress: stepProgress,
                  ambientValue: ambientValue,
                ),
              ),
            ),
            ?packetWidget,
          ],
        );
      },
    );
  }

  Widget _positionedCaPacket(Offset pos, double stageWidth, Widget child) {
    const double boxW = 166;
    final double maxLeft = math.max(4.0, stageWidth - boxW - 4);
    final double left = (pos.dx + 4).clamp(4.0, maxLeft).toDouble();
    return Positioned(
      left: left,
      top: pos.dy - 21,
      width: boxW,
      height: 42,
      child: IgnorePointer(
        child: Align(
          alignment: Alignment.centerLeft,
          child: child,
        ),
      ),
    );
  }
}

class _MobileCaPathPainter extends CustomPainter {
  const _MobileCaPathPainter({
    required this.browserAnchor,
    required this.control,
    required this.caAnchor,
    required this.stepProgress,
    required this.ambientValue,
  });

  final Offset browserAnchor;
  final Offset control;
  final Offset caAnchor;
  final double stepProgress;
  final double ambientValue;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(browserAnchor.dx, browserAnchor.dy)
      ..quadraticBezierTo(control.dx, control.dy, caAnchor.dx, caAnchor.dy);
    final wireColor =
        stepProgress > 0.62 ? AppColors.commonKey : AppColors.certificate;

    canvas.drawPath(
      path,
      Paint()
        ..color = wireColor.withValues(alpha: 0.24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    _drawDashedPath(
      canvas,
      path,
      color: wireColor.withValues(alpha: 0.95),
      strokeWidth: 2.3,
      dashLength: 8,
      gapLength: 6,
      phase: -ambientValue * 96,
    );

    if (stepProgress <= 0.36) {
      final t = (stepProgress / 0.34).clamp(0.0, 1.0);
      final tTail = (t - 0.18).clamp(0.0, 1.0);
      _drawCometTrail(
        canvas,
        StageGeometry.evalQuadratic(browserAnchor, control, caAnchor, tTail),
        StageGeometry.evalQuadratic(browserAnchor, control, caAnchor, t),
        AppColors.certificate,
      );
    } else if (stepProgress >= 0.62 && stepProgress <= 0.90) {
      final t = ((stepProgress - 0.62) / 0.26).clamp(0.0, 1.0);
      final tTail = (t - 0.18).clamp(0.0, 1.0);
      _drawCometTrail(
        canvas,
        StageGeometry.evalQuadratic(caAnchor, control, browserAnchor, tTail),
        StageGeometry.evalQuadratic(caAnchor, control, browserAnchor, t),
        AppColors.commonKey,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MobileCaPathPainter oldDelegate) {
    return oldDelegate.stepProgress != stepProgress ||
        oldDelegate.ambientValue != ambientValue;
  }
}

class _PacketBadge extends StatelessWidget {
  const _PacketBadge({
    required this.icon,
    required this.label,
    required this.subLabel,
    required this.color,
    required this.language,
    this.secondaryAccent,
    this.compact = false,
    this.forceMonoLabel = false,
  });

  final IconData icon;
  final String label;
  final String subLabel;
  final Color color;
  final AppLanguage language;
  final Color? secondaryAccent;
  final bool compact;
  final bool forceMonoLabel;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: language.textDirection,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 10,
          vertical: compact ? 3 : 6,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceDeep.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: color, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.35),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: compact ? 13 : 15, color: secondaryAccent ?? color),
            const SizedBox(width: 5),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: forceMonoLabel
                        ? AppFonts.mono(
                            fontSize: compact ? 9.5 : 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          )
                        : AppFonts.ui(
                            language,
                            fontSize: compact ? 9.5 : 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                  ),
                  Text(
                    subLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.ui(
                      language,
                      fontSize: compact ? 8 : 9,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BundledCertAndKeyPacket extends StatelessWidget {
  const _BundledCertAndKeyPacket({
    required this.language,
    this.compact = false,
  });

  final AppLanguage language;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: language.textDirection,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 9,
          vertical: compact ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceDeep.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.publicKey, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.publicKey.withValues(alpha: 0.35),
              blurRadius: 12,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.workspace_premium_rounded,
              size: compact ? 12 : 14,
              color: AppColors.certificate,
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                AppStrings.packetCertLabel.resolve(language),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.ui(
                  language,
                  fontSize: compact ? 9 : 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.certificate,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(
                '+',
                style: AppFonts.mono(
                  fontSize: compact ? 10 : 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Icon(
              Icons.vpn_key_rounded,
              size: compact ? 12 : 14,
              color: AppColors.publicKey,
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                AppStrings.packetPubKeyLabel.resolve(language),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.ui(
                  language,
                  fontSize: compact ? 9 : 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.publicKey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
