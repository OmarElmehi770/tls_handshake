import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/simulation_step.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';
import 'package:tls_handshake/ui/features/simulation/controller/simulation_controller.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/box_locking_micro_stage.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/hacker_overlay.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/network_node.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/packet_animator.dart';

/// Main interactive 3-node network diagram canvas with smooth Zoom & Pan
/// (`InteractiveViewer` + `TransformationController`) and a fixed floating
/// Zoom Control Pill in the bottom corner.
///
/// Renders the classic horizontal 3-node diagram on desktop (`>= 900px`) and a
/// vertical stack with vertical packet flow on mobile (`< 900px`).
class StageCanvas extends StatefulWidget {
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
  State<StageCanvas> createState() => _StageCanvasState();
}

class _StageCanvasState extends State<StageCanvas>
    with SingleTickerProviderStateMixin {
  static const double _minScale = 0.4;
  static const double _maxScale = 2.5;

  late final TransformationController _transformationController;
  late final AnimationController _zoomAnimController;
  Animation<Matrix4>? _matrixAnimation;

  Size? _lastViewportSize;
  bool? _lastIsMobile;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..addListener(_handleZoomAnimationTick);
  }

  void _handleZoomAnimationTick() {
    final anim = _matrixAnimation;
    if (anim != null) {
      _transformationController.value = anim.value;
    }
  }

  @override
  void dispose() {
    _zoomAnimController.removeListener(_handleZoomAnimationTick);
    _zoomAnimController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  Matrix4 _computeDefaultMatrix({
    required double viewportW,
    required double viewportH,
    required bool isMobile,
  }) {
    if (isMobile) {
      // Fit the entire vertical stack cleanly inside the initial mobile viewport
      // without horizontal clipping.
      final double fitScale =
          math.min(1.0, (viewportH - 12.0) / 590.0).clamp(0.76, 1.0);
      final double dx = (viewportW - viewportW * fitScale) / 2.0;
      const double dy = 4.0;
      return Matrix4.translationValues(dx, dy, 0.0)
        ..multiply(Matrix4.diagonal3Values(fitScale, fitScale, 1.0));
    }

    final double diagramW = math.max(viewportW, 640.0);
    final double diagramH = math.max(viewportH, 500.0);
    final double fitScale = math
        .min(1.0, math.min(viewportW / diagramW, viewportH / diagramH))
        .clamp(_minScale, 1.0);
    final double dx = (viewportW - diagramW * fitScale) / 2.0;
    final double dy = (viewportH - diagramH * fitScale) / 2.0;
    return Matrix4.translationValues(dx, dy, 0.0)
      ..multiply(Matrix4.diagonal3Values(fitScale, fitScale, 1.0));
  }

  void _syncInitialMatrixIfNeeded({
    required Size viewportSize,
    required bool isMobile,
  }) {
    final bool layoutChanged = _lastViewportSize == null ||
        _lastIsMobile != isMobile ||
        (_lastViewportSize!.width - viewportSize.width).abs() > 1.0 ||
        (_lastViewportSize!.height - viewportSize.height).abs() > 1.0;

    if (!layoutChanged) return;

    _lastViewportSize = viewportSize;
    _lastIsMobile = isMobile;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _zoomAnimController.stop();
      _transformationController.value = _computeDefaultMatrix(
        viewportW: viewportSize.width,
        viewportH: viewportSize.height,
        isMobile: isMobile,
      );
    });
  }

  void _animateToMatrix(Matrix4 target) {
    _zoomAnimController.stop();
    _matrixAnimation = Matrix4Tween(
      begin: _transformationController.value.clone(),
      end: target,
    ).animate(
      CurvedAnimation(
        parent: _zoomAnimController,
        curve: Curves.easeOutCubic,
      ),
    );
    _zoomAnimController.forward(from: 0.0);
  }

  void _zoomBy(double factor) {
    final viewport = _lastViewportSize;
    if (viewport == null) return;

    final current = _transformationController.value;
    final currentScale = current.getMaxScaleOnAxis().clamp(_minScale, _maxScale);
    final targetScale = (currentScale * factor).clamp(_minScale, _maxScale);
    final effectiveFactor = targetScale / currentScale;
    if ((effectiveFactor - 1.0).abs() < 0.001) return;

    final cx = viewport.width / 2.0;
    final cy = viewport.height / 2.0;
    final target = Matrix4.translationValues(cx, cy, 0.0)
      ..multiply(Matrix4.diagonal3Values(effectiveFactor, effectiveFactor, 1.0))
      ..multiply(Matrix4.translationValues(-cx, -cy, 0.0))
      ..multiply(current);

    _animateToMatrix(target);
  }

  void _resetView() {
    final viewport = _lastViewportSize;
    final isMobile = _lastIsMobile;
    if (viewport == null || isMobile == null) return;

    _animateToMatrix(
      _computeDefaultMatrix(
        viewportW: viewport.width,
        viewportH: viewport.height,
        isMobile: isMobile,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.controller.currentStep;
    final language = widget.controller.language;
    final screenSize = MediaQuery.sizeOf(context);
    final isMobileViewport = screenSize.width < 900;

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
          final double viewportW = constraints.maxWidth;
          final double viewportH = constraints.hasBoundedHeight
              ? constraints.maxHeight
              : (isMobileViewport
                  ? (screenSize.height * 0.64).clamp(460.0, 580.0)
                  : math.max(520.0, screenSize.height * 0.72));

          _syncInitialMatrixIfNeeded(
            viewportSize: Size(viewportW, viewportH),
            isMobile: isMobileViewport,
          );

          final Widget diagramContent = isMobileViewport
              ? SizedBox(
                  width: viewportW,
                  child: _buildMobileVerticalStage(),
                )
              : SizedBox(
                  width: math.max(viewportW, 640.0),
                  height: math.max(viewportH, 500.0),
                  child: _buildDesktopDiagram(
                    math.max(viewportW, 640.0),
                    math.max(viewportH, 500.0),
                  ),
                );

          return SizedBox(
            width: viewportW,
            height: viewportH,
            child: Stack(
              children: [
                // Static cybersecurity grid backdrop
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CyberGridPainter(
                      accentColor: step.stage.accentColor,
                    ),
                  ),
                ),

                // Smooth Zoom & Pan diagram area
                Positioned.fill(
                  child: InteractiveViewer(
                    transformationController: _transformationController,
                    minScale: _minScale,
                    maxScale: _maxScale,
                    boundaryMargin: const EdgeInsets.all(120),
                    constrained: false,
                    panEnabled: true,
                    scaleEnabled: true,
                    onInteractionStart: (_) => _zoomAnimController.stop(),
                    child: diagramContent,
                  ),
                ),

                // Fixed Paused indicator (stays anchored outside zoom transform)
                if (widget.controller.isPaused)
                  PositionedDirectional(
                    top: 12,
                    start: 14,
                    child: _PausedCanvasBadge(language: language),
                  ),

                // Fixed translucent Zoom Control Pill (bottom-left in RTL, bottom-right in LTR)
                PositionedDirectional(
                  bottom: 10,
                  end: 12,
                  child: ValueListenableBuilder<Matrix4>(
                    valueListenable: _transformationController,
                    builder: (context, matrix, _) {
                      final scale = matrix
                          .getMaxScaleOnAxis()
                          .clamp(_minScale, _maxScale);
                      return _ZoomControlPill(
                        language: language,
                        scale: scale,
                        minScale: _minScale,
                        maxScale: _maxScale,
                        onZoomIn: () => _zoomBy(1.25),
                        onZoomOut: () => _zoomBy(0.8),
                        onReset: _resetView,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMobileVerticalStage() {
    final step = widget.controller.currentStep;
    final progress = widget.controller.stepProgress;
    final language = widget.controller.language;
    final ambientValue = widget.ambientValue;

    return Stack(
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Padding(
            padding: EdgeInsets.only(
              left: step.stepNumber == 4 ? 22 : 10,
              right: 10,
              top: 10,
              bottom: 52,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Certificate Authority (CA) at the top
                Directionality(
                  textDirection: language.textDirection,
                  child: NetworkNode(
                    type: NetworkNodeType.ca,
                    vaultItems: widget.controller.caVaultItems,
                    stepNumber: step.stepNumber,
                    stepProgress: progress,
                    ambientValue: ambientValue,
                    language: language,
                    isCaScanning: widget.controller.isCaScanning,
                    isCaVerifiedFlash: widget.controller.isCaVerifiedFlash,
                    compact: true,
                  ),
                ),
                const SizedBox(height: 8),

                // 2. Web Server
                Directionality(
                  textDirection: language.textDirection,
                  child: NetworkNode(
                    type: NetworkNodeType.server,
                    vaultItems: widget.controller.serverVaultItems,
                    stepNumber: step.stepNumber,
                    stepProgress: progress,
                    ambientValue: ambientValue,
                    language: language,
                    isSyncedCommonKey: widget.controller.isSyncedCommonKey,
                    compact: true,
                  ),
                ),

                // Step 6: 3-phase Box Unlocking Micro-Animation directly below Web Server
                if (step.stepNumber == 6) ...[
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: language.textDirection,
                    child: BoxUnlockingMicroStage(
                      stepProgress: progress,
                      language: language,
                      compact: true,
                    ),
                  ),
                ],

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
                    vaultItems: widget.controller.browserVaultItems,
                    stepNumber: step.stepNumber,
                    stepProgress: progress,
                    ambientValue: ambientValue,
                    language: language,
                    isBrowserHttps: widget.controller.isBrowserHttps,
                    isBrowserVerified: widget.controller.isBrowserVerified,
                    isSyncedCommonKey: widget.controller.isSyncedCommonKey,
                    compact: true,
                  ),
                ),

                // Step 5: 3-phase Box Locking Micro-Animation directly below Browser
                if (step.stepNumber == 5) ...[
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: language.textDirection,
                    child: BoxLockingMicroStage(
                      stepProgress: progress,
                      language: language,
                      compact: true,
                    ),
                  ),
                ],

                // 5. Step 7 Hybrid Summary Banner cleanly below Browser
                if (step.stepNumber == 7) ...[
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: language.textDirection,
                    child: _Step7SummaryBanner(
                      language: language,
                      onOpenSpeedComparison: widget.onOpenSpeedComparison,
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
    final step = widget.controller.currentStep;
    final progress = widget.controller.stepProgress;
    final language = widget.controller.language;
    final ambientValue = widget.ambientValue;

    const double edgeMargin = 16.0;
    final double nodeWidth = (w * 0.285).clamp(205.0, 260.0);
    final double caWidth = (w * 0.31).clamp(215.0, 285.0);
    final double gapWidth = w - (edgeMargin * 2) - (nodeWidth * 2);
    final double hackerWidth = (gapWidth - 22.0).clamp(200.0, 290.0);

    final double caTop = 12.0;
    final double caLeft = (w - caWidth) / 2;

    final double nodesTop = (h * 0.19).clamp(96.0, 138.0);
    final double serverLeft = edgeMargin;
    final double browserLeft = w - edgeMargin - nodeWidth;

    final double wireY = nodesTop + 82.0;
    final double hackerTop = (wireY + 82.0).clamp(235.0, h - 182.0);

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
                vaultItems: widget.controller.caVaultItems,
                stepNumber: step.stepNumber,
                stepProgress: progress,
                ambientValue: ambientValue,
                language: language,
                isCaScanning: widget.controller.isCaScanning,
                isCaVerifiedFlash: widget.controller.isCaVerifiedFlash,
              ),
            ),
          ),
          Positioned(
            left: serverLeft,
            top: nodesTop,
            width: nodeWidth,
            child: Directionality(
              textDirection: language.textDirection,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NetworkNode(
                    type: NetworkNodeType.server,
                    vaultItems: widget.controller.serverVaultItems,
                    stepNumber: step.stepNumber,
                    stepProgress: progress,
                    ambientValue: ambientValue,
                    language: language,
                    isSyncedCommonKey: widget.controller.isSyncedCommonKey,
                  ),
                  if (step.stepNumber == 6) ...[
                    const SizedBox(height: 8),
                    BoxUnlockingMicroStage(
                      stepProgress: progress,
                      language: language,
                    ),
                  ],
                ],
              ),
            ),
          ),
          Positioned(
            left: browserLeft,
            top: nodesTop,
            width: nodeWidth,
            child: Directionality(
              textDirection: language.textDirection,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NetworkNode(
                    type: NetworkNodeType.browser,
                    vaultItems: widget.controller.browserVaultItems,
                    stepNumber: step.stepNumber,
                    stepProgress: progress,
                    ambientValue: ambientValue,
                    language: language,
                    isBrowserHttps: widget.controller.isBrowserHttps,
                    isBrowserVerified: widget.controller.isBrowserVerified,
                    isSyncedCommonKey: widget.controller.isSyncedCommonKey,
                  ),
                  if (step.stepNumber == 5) ...[
                    const SizedBox(height: 8),
                    BoxLockingMicroStage(
                      stepProgress: progress,
                      language: language,
                    ),
                  ],
                ],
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
          if (step.stepNumber == 7)
            Positioned(
              left: 16,
              right: 16,
              bottom: 52,
              child: Directionality(
                textDirection: language.textDirection,
                child: _Step7SummaryBanner(
                  language: language,
                  onOpenSpeedComparison: widget.onOpenSpeedComparison,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Floating translucent pill fixed in the stage corner for Zoom In, Zoom Out,
/// live zoom percentage, and animated Reset View.
class _ZoomControlPill extends StatelessWidget {
  const _ZoomControlPill({
    required this.language,
    required this.scale,
    required this.minScale,
    required this.maxScale,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onReset,
  });

  final AppLanguage language;
  final double scale;
  final double minScale;
  final double maxScale;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final canZoomOut = scale > minScale + 0.01;
    final canZoomIn = scale < maxScale - 0.01;
    final percentText = '${(scale * 100).round()}%';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ZoomIconBtn(
              icon: Icons.remove_rounded,
              tooltip: AppStrings.zoomOutTooltip.resolve(language),
              onTap: canZoomOut ? onZoomOut : null,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                percentText,
                style: AppFonts.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            _ZoomIconBtn(
              icon: Icons.add_rounded,
              tooltip: AppStrings.zoomInTooltip.resolve(language),
              onTap: canZoomIn ? onZoomIn : null,
            ),
            Container(
              width: 1,
              height: 16,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              color: AppColors.border,
            ),
            _ZoomIconBtn(
              icon: Icons.restart_alt_rounded,
              tooltip: AppStrings.resetViewTooltip.resolve(language),
              onTap: onReset,
              accentColor: AppColors.publicKey,
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomIconBtn extends StatelessWidget {
  const _ZoomIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.accentColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final color = enabled
        ? (accentColor ?? AppColors.textPrimary)
        : AppColors.textSecondary.withValues(alpha: 0.38);

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 26,
          height: 26,
          child: Icon(icon, size: 16, color: color),
        ),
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
