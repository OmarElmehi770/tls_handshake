import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/simulation_step.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';
import 'package:tls_handshake/ui/features/simulation/controller/simulation_controller.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/hacker_overlay.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/network_node.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/packet_animator.dart';

/// Main interactive 3-node network diagram canvas.
/// Renders the classic horizontal 3-node diagram on desktop/tablet (`>= 900px`)
/// and switches to a clean vertical stack with vertical packet flow on mobile
/// (`< 900px`) so nothing overflows or clips horizontally.
class StageCanvas extends StatelessWidget {
  const StageCanvas({
    super.key,
    required this.controller,
    required this.ambientValue,
    required this.onOpenSpeedComparison,
  });

  final SimulationController controller;
  final double ambientValue;
  final VoidCallback onOpenSpeedComparison;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobileViewport = MediaQuery.sizeOf(context).width < 900;
          if (isMobileViewport) {
            final verticalStage = _buildMobileVerticalStage();
            if (constraints.hasBoundedHeight) {
              return SingleChildScrollView(child: verticalStage);
            }
            return verticalStage;
          }

          final double w = math.max(constraints.maxWidth, 580.0);
          final double h = math.max(constraints.maxHeight, 500.0);

          final Widget canvas = SizedBox(
            width: w,
            height: h,
            child: _buildDesktopDiagram(w, h),
          );

          if (constraints.maxWidth < 580 || constraints.maxHeight < 500) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(child: canvas),
            );
          }
          return canvas;
        },
      ),
    );
  }

  Widget _buildMobileVerticalStage() {
    final step = controller.currentStep;
    final progress = controller.stepProgress;
    final language = controller.language;

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _CyberGridPainter(accentColor: step.stage.accentColor),
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Padding(
            padding: EdgeInsets.only(
              left: step.stepNumber == 4 ? 22 : 10,
              right: 10,
              top: 10,
              bottom: 10,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (controller.isPaused) ...[
                  Directionality(
                    textDirection: language.textDirection,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _PausedCanvasBadge(language: language),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],

                // 1. Certificate Authority (CA) at the top
                Directionality(
                  textDirection: language.textDirection,
                  child: NetworkNode(
                    type: NetworkNodeType.ca,
                    vaultItems: controller.caVaultItems,
                    stepNumber: step.stepNumber,
                    stepProgress: progress,
                    ambientValue: ambientValue,
                    language: language,
                    isCaScanning: controller.isCaScanning,
                    isCaVerifiedFlash: controller.isCaVerifiedFlash,
                    compact: true,
                  ),
                ),
                const SizedBox(height: 8),

                // 2. Web Server
                Directionality(
                  textDirection: language.textDirection,
                  child: NetworkNode(
                    type: NetworkNodeType.server,
                    vaultItems: controller.serverVaultItems,
                    stepNumber: step.stepNumber,
                    stepProgress: progress,
                    ambientValue: ambientValue,
                    language: language,
                    isSyncedCommonKey: controller.isSyncedCommonKey,
                    compact: true,
                  ),
                ),

                // 3. Vertical Network Wire + Inline Hacker Overlay Corridor
                SizedBox(
                  height: 174,
                  child: LayoutBuilder(
                    builder: (context, corridor) {
                      final cw = corridor.maxWidth;
                      final ch = corridor.maxHeight;
                      final wireX = (cw * 0.23).clamp(72.0, 118.0);
                      final hackerLeft = math.max(wireX + 74.0, 146.0);
                      final hackerWidth = math.max(120.0, cw - hackerLeft);

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: MobileVerticalPathsPainter(
                                wireX: wireX,
                                hackerLeft: hackerLeft,
                                stepNumber: step.stepNumber,
                                stepProgress: progress,
                                ambientValue: ambientValue,
                              ),
                            ),
                          ),
                          Positioned(
                            left: hackerLeft,
                            top: 0,
                            bottom: 0,
                            width: hackerWidth,
                            child: Center(
                              child: Directionality(
                                textDirection: language.textDirection,
                                child: HackerOverlay(
                                  stepNumber: step.stepNumber,
                                  stepProgress: progress,
                                  ambientValue: ambientValue,
                                  inspection: step.hackerInspection,
                                  language: language,
                                  compact: true,
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: MobileVerticalPacketAnimator(
                              corridorSize: Size(cw, ch),
                              wireX: wireX,
                              hackerLeft: hackerLeft,
                              stepNumber: step.stepNumber,
                              stepProgress: progress,
                              ambientValue: ambientValue,
                              language: language,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // 4. Browser (Client) at the bottom
                Directionality(
                  textDirection: language.textDirection,
                  child: NetworkNode(
                    type: NetworkNodeType.browser,
                    vaultItems: controller.browserVaultItems,
                    stepNumber: step.stepNumber,
                    stepProgress: progress,
                    ambientValue: ambientValue,
                    language: language,
                    isBrowserHttps: controller.isBrowserHttps,
                    isBrowserVerified: controller.isBrowserVerified,
                    isSyncedCommonKey: controller.isSyncedCommonKey,
                    compact: true,
                  ),
                ),

                // 5. Step 7 Hybrid Summary Banner cleanly below Browser
                if (step.stepNumber == 7) ...[
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: language.textDirection,
                    child: _Step7SummaryBanner(
                      language: language,
                      onOpenSpeedComparison: onOpenSpeedComparison,
                      compact: true,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Step 4 CA Verification curve & packet along the left gutter
        if (step.stepNumber == 4)
          Positioned.fill(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: MobileCaVerificationOverlay(
                stepProgress: progress,
                ambientValue: ambientValue,
                language: language,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDesktopDiagram(double w, double h) {
    final step = controller.currentStep;
    final progress = controller.stepProgress;
    final language = controller.language;

    const double edgeMargin = 16.0;
    final double nodeWidth = (w * 0.285).clamp(205.0, 260.0);
    final double caWidth = (w * 0.31).clamp(215.0, 285.0);
    final double gapWidth = w - (edgeMargin * 2) - (nodeWidth * 2);
    final double hackerWidth = (gapWidth - 22.0).clamp(200.0, 290.0);

    final double caTop = 12.0;
    final double caLeft = (w - caWidth) / 2;

    final double nodesTop = (h * 0.22).clamp(104.0, 146.0);
    final double serverLeft = edgeMargin;
    final double browserLeft = w - edgeMargin - nodeWidth;

    final double wireY = nodesTop + 82.0;
    final double hackerTop = (wireY + 86.0).clamp(240.0, h - 165.0);

    final geometry = StageGeometry(
      serverWireAnchor: Offset(serverLeft + nodeWidth, wireY),
      browserWireAnchor: Offset(browserLeft, wireY),
      caLeftAnchor: Offset(caLeft, caTop + 44),
      caRightAnchor: Offset(caLeft + caWidth, caTop + 44),
      serverCaAnchor: Offset(serverLeft + nodeWidth * 0.65, nodesTop),
      browserCaAnchor: Offset(browserLeft + nodeWidth * 0.35, nodesTop),
      wireMidpoint: Offset(w / 2, wireY),
      hackerTapAnchor: Offset(w / 2, hackerTop),
    );

    // Force LTR coordinate space inside the Stack so CustomPainter offsets and
    // Positioned(left:, top:) align identically regardless of app RTL/LTR mode.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CyberGridPainter(
                accentColor: step.stage.accentColor,
              ),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: NetworkPathsPainter(
                geometry: geometry,
                stepNumber: step.stepNumber,
                stepProgress: progress,
                ambientValue: ambientValue,
              ),
            ),
          ),
          Positioned(
            left: caLeft,
            top: caTop,
            width: caWidth,
            child: Directionality(
              textDirection: language.textDirection,
              child: NetworkNode(
                type: NetworkNodeType.ca,
                vaultItems: controller.caVaultItems,
                stepNumber: step.stepNumber,
                stepProgress: progress,
                ambientValue: ambientValue,
                language: language,
                isCaScanning: controller.isCaScanning,
                isCaVerifiedFlash: controller.isCaVerifiedFlash,
              ),
            ),
          ),
          Positioned(
            left: serverLeft,
            top: nodesTop,
            width: nodeWidth,
            child: Directionality(
              textDirection: language.textDirection,
              child: NetworkNode(
                type: NetworkNodeType.server,
                vaultItems: controller.serverVaultItems,
                stepNumber: step.stepNumber,
                stepProgress: progress,
                ambientValue: ambientValue,
                language: language,
                isSyncedCommonKey: controller.isSyncedCommonKey,
              ),
            ),
          ),
          Positioned(
            left: browserLeft,
            top: nodesTop,
            width: nodeWidth,
            child: Directionality(
              textDirection: language.textDirection,
              child: NetworkNode(
                type: NetworkNodeType.browser,
                vaultItems: controller.browserVaultItems,
                stepNumber: step.stepNumber,
                stepProgress: progress,
                ambientValue: ambientValue,
                language: language,
                isBrowserHttps: controller.isBrowserHttps,
                isBrowserVerified: controller.isBrowserVerified,
                isSyncedCommonKey: controller.isSyncedCommonKey,
              ),
            ),
          ),
          Positioned(
            left: (w - hackerWidth) / 2,
            top: hackerTop,
            width: hackerWidth,
            child: Directionality(
              textDirection: language.textDirection,
              child: HackerOverlay(
                stepNumber: step.stepNumber,
                stepProgress: progress,
                ambientValue: ambientValue,
                inspection: step.hackerInspection,
                language: language,
              ),
            ),
          ),
          Positioned.fill(
            child: PacketAnimator(
              geometry: geometry,
              stepNumber: step.stepNumber,
              stepProgress: progress,
              ambientValue: ambientValue,
              language: language,
            ),
          ),
          if (controller.isPaused)
            Positioned(
              left: 14,
              top: 12,
              child: Directionality(
                textDirection: language.textDirection,
                child: _PausedCanvasBadge(language: language),
              ),
            ),
          if (step.stepNumber == 7)
            Positioned(
              left: 16,
              right: 16,
              bottom: 10,
              child: Directionality(
                textDirection: language.textDirection,
                child: _Step7SummaryBanner(
                  language: language,
                  onOpenSpeedComparison: onOpenSpeedComparison,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PausedCanvasBadge extends StatelessWidget {
  const _PausedCanvasBadge({required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.privateKey.withValues(alpha: 0.85),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.privateKey.withValues(alpha: 0.25),
            blurRadius: 14,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.pause_circle_filled_rounded,
            size: 16,
            color: AppColors.privateKey,
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.pausedBadge.resolve(language),
                style: AppFonts.ui(
                  language,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.privateKey,
                ),
              ),
              Text(
                AppStrings.pausedHint.resolve(language),
                style: AppFonts.ui(
                  language,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Step7SummaryBanner extends StatelessWidget {
  const _Step7SummaryBanner({
    required this.language,
    required this.onOpenSpeedComparison,
    this.compact = false,
  });

  final AppLanguage language;
  final VoidCallback onOpenSpeedComparison;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 14,
          vertical: compact ? 7 : 8,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.commonKey.withValues(alpha: 0.65),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.commonKey.withValues(alpha: 0.16),
              blurRadius: 16,
            ),
          ],
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 7,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 15,
                  color: AppColors.commonKey,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    AppStrings.step7SummaryBanner.resolve(language),
                    style: AppFonts.ui(
                      language,
                      fontSize: compact ? 11 : 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: onOpenSpeedComparison,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.commonKey.withValues(alpha: 0.2),
                foregroundColor: AppColors.commonKey,
                side: BorderSide(
                  color: AppColors.commonKey.withValues(alpha: 0.7),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 10 : 12,
                  vertical: compact ? 6 : 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.speed_rounded, size: 15),
              label: Text(
                AppStrings.step7CompareShortBtn.resolve(language),
                style: AppFonts.ui(
                  language,
                  fontSize: compact ? 11 : 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.commonKey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints a faint technical grid background and subtle radial vignette.
class _CyberGridPainter extends CustomPainter {
  const _CyberGridPainter({required this.accentColor});

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bgShader = RadialGradient(
      center: const Alignment(0, -0.2),
      radius: 0.9,
      colors: [
        accentColor.withValues(alpha: 0.08),
        AppColors.background.withValues(alpha: 0.0),
      ],
    ).createShader(Offset.zero & size);

    canvas.drawRect(Offset.zero & size, Paint()..shader = bgShader);

    final gridPaint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.22)
      ..strokeWidth = 0.7;

    const double spacing = 36;
    for (double x = spacing; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = spacing; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CyberGridPainter oldDelegate) {
    return oldDelegate.accentColor != accentColor;
  }
}
