import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/simulation_step.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';
import 'package:tls_handshake/ui/features/simulation/controller/simulation_controller.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/control_bar.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/explanation_panel.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/header_bar.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/speed_comparison_modal.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/stage_canvas.dart';

/// Main interactive screen hosting the TLS Handshake simulation, responsive
/// desktop/tablet/mobile layouts, and global Spacebar/keyboard shortcuts.
class SimulationScreen extends StatefulWidget {
  const SimulationScreen({
    super.key,
    this.controller,
  });

  /// Optional injected controller (used by root app and tests).
  final SimulationController? controller;

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen>
    with TickerProviderStateMixin {
  static const Duration _baseAmbientDuration = Duration(milliseconds: 11000);

  late final SimulationController _controller;
  late final bool _ownsController;
  late final AnimationController _stepAnimController;
  late final AnimationController _ambientController;

  int _lastReplayNonce = -1;
  bool _lastPaused = false;
  double _lastSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SimulationController();
    _lastPaused = _controller.isPaused;
    _lastSpeed = _controller.playbackSpeed;

    _stepAnimController = AnimationController(
      vsync: this,
      duration:
          _controller.scaledDuration(_controller.currentStep.animationDuration),
    )
      ..addListener(_handleStepAnimTick)
      ..addStatusListener(_handleStepAnimStatus);

    _ambientController = AnimationController(
      vsync: this,
      duration: _controller.scaledDuration(_baseAmbientDuration),
    )..addStatusListener(_handleAmbientStatus);

    if (!_controller.isPaused) {
      _ambientController.forward();
    }

    _controller.addListener(_handleControllerChanged);
    HardwareKeyboard.instance.addHandler(_onHardwareKey);
    _restartStepAnimationIfNeeded();
  }

  void _handleStepAnimTick() {
    _controller.updateProgress(_stepAnimController.value);
  }

  void _handleStepAnimStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _controller.onStepAnimationCompleted();
    }
  }

  void _handleAmbientStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_controller.isPaused) {
      _ambientController.forward(from: 0.0);
    }
  }

  void _handleControllerChanged() {
    final bool restarted = _restartStepAnimationIfNeeded();

    if (!restarted && _lastSpeed != _controller.playbackSpeed) {
      _lastSpeed = _controller.playbackSpeed;
      _stepAnimController.duration =
          _controller.scaledDuration(_controller.currentStep.animationDuration);
      _ambientController.duration =
          _controller.scaledDuration(_baseAmbientDuration);
      if (!_controller.isPaused) {
        if (_stepAnimController.value < 1.0) {
          _stepAnimController.forward();
        }
        if (_ambientController.value >= 1.0) {
          _ambientController.forward(from: 0.0);
        } else {
          _ambientController.forward();
        }
      }
    }

    if (_lastPaused != _controller.isPaused) {
      _lastPaused = _controller.isPaused;
      if (_controller.isPaused) {
        _stepAnimController.stop(canceled: false);
        _ambientController.stop(canceled: false);
      } else {
        if (_stepAnimController.value < 1.0) {
          _stepAnimController.forward();
        }
        if (_ambientController.value >= 1.0) {
          _ambientController.forward(from: 0.0);
        } else {
          _ambientController.forward();
        }
      }
    }
  }

  bool _restartStepAnimationIfNeeded() {
    if (_lastReplayNonce == _controller.replayNonce) return false;
    _lastReplayNonce = _controller.replayNonce;
    _lastPaused = _controller.isPaused;
    _lastSpeed = _controller.playbackSpeed;

    _stepAnimController.duration =
        _controller.scaledDuration(_controller.currentStep.animationDuration);
    _ambientController.duration =
        _controller.scaledDuration(_baseAmbientDuration);

    if (!_controller.isPaused) {
      _stepAnimController.forward(from: 0.0);
      if (!_ambientController.isAnimating) {
        if (_ambientController.value >= 1.0) {
          _ambientController.forward(from: 0.0);
        } else {
          _ambientController.forward();
        }
      }
    } else {
      _stepAnimController.value = 0.0;
    }
    return true;
  }

  void _openSpeedComparison() {
    showDialog<void>(
      context: context,
      builder: (_) => SpeedComparisonModal(language: _controller.language),
    );
  }

  void _openStepExplanationSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final language = _controller.language;
            return Directionality(
              textDirection: language.textDirection,
              child: DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.72,
                minChildSize: 0.45,
                maxChildSize: 0.92,
                builder: (context, scrollController) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                    child: Column(
                      children: [
                        Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: ExplanationPanel(
                            step: _controller.currentStep,
                            stepProgress: _controller.stepProgress,
                            language: language,
                            onOpenSpeedComparison: () {
                              Navigator.of(sheetContext).pop();
                              _openSpeedComparison();
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  bool _onHardwareKey(KeyEvent event) {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return false;
    }

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) {
        _controller.togglePause();
      }
      return true;
    }

    if (event is! KeyDownEvent) return false;

    if (key == LogicalKeyboardKey.arrowRight) {
      if (_controller.language.isArabic) {
        _controller.previousStep();
      } else {
        _controller.nextStep();
      }
      return true;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      if (_controller.language.isArabic) {
        _controller.nextStep();
      } else {
        _controller.previousStep();
      }
      return true;
    }
    if (key == LogicalKeyboardKey.keyR) {
      _controller.replayStep();
      return true;
    }

    final digitKeys = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.digit6,
      LogicalKeyboardKey.digit7,
    ];
    final digitIdx = digitKeys.indexOf(key);
    if (digitIdx != -1) {
      _controller.goToStep(digitIdx);
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onHardwareKey);
    _controller.removeListener(_handleControllerChanged);
    _stepAnimController.dispose();
    _ambientController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([_controller, _ambientController]),
          builder: (context, _) {
            final step = _controller.currentStep;
            final ambient = _ambientController.value;
            final language = _controller.language;

            return LayoutBuilder(
              builder: (context, rootConstraints) {
                final isMobile = rootConstraints.maxWidth < 900;
                final double outerPad = isMobile ? 8 : 12;
                final double gap = isMobile ? 8 : 10;

                return Padding(
                  padding: EdgeInsets.all(outerPad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HeaderBar(
                        currentStep: step,
                        language: language,
                        onLanguageChanged: _controller.setLanguage,
                      ),
                      SizedBox(height: gap),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final isWideDesktop =
                                constraints.maxWidth >= 960 &&
                                    constraints.maxHeight >= 480;

                            if (isWideDesktop) {
                              final panelWidth = (constraints.maxWidth * 0.29)
                                  .clamp(320.0, 385.0);
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(
                                    width: panelWidth,
                                    child: ExplanationPanel(
                                      step: step,
                                      stepProgress: _controller.stepProgress,
                                      language: language,
                                      onOpenSpeedComparison:
                                          _openSpeedComparison,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: StageCanvas(
                                      controller: _controller,
                                      ambientValue: ambient,
                                      onOpenSpeedComparison:
                                          _openSpeedComparison,
                                    ),
                                  ),
                                ],
                              );
                            }

                            if (isMobile) {
                              return SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _MobileStepQuickBar(
                                      step: step,
                                      language: language,
                                      onOpenGuide: _openStepExplanationSheet,
                                    ),
                                    const SizedBox(height: 8),
                                    StageCanvas(
                                      controller: _controller,
                                      ambientValue: ambient,
                                      onOpenSpeedComparison:
                                          _openSpeedComparison,
                                    ),
                                    const SizedBox(height: 8),
                                    ExplanationPanel(
                                      step: step,
                                      stepProgress: _controller.stepProgress,
                                      language: language,
                                      onOpenSpeedComparison:
                                          _openSpeedComparison,
                                    ),
                                  ],
                                ),
                              );
                            }

                            // Narrow desktop / short-height tablet fallback
                            return SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(
                                    height: 540,
                                    child: StageCanvas(
                                      controller: _controller,
                                      ambientValue: ambient,
                                      onOpenSpeedComparison:
                                          _openSpeedComparison,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ExplanationPanel(
                                    step: step,
                                    stepProgress: _controller.stepProgress,
                                    language: language,
                                    onOpenSpeedComparison:
                                        _openSpeedComparison,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: gap),
                      ControlBar(controller: _controller),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Compact quick-summary header above the vertical mobile stage with a button
/// to open the full step guide in a bottom sheet.
class _MobileStepQuickBar extends StatelessWidget {
  const _MobileStepQuickBar({
    required this.step,
    required this.language,
    required this.onOpenGuide,
  });

  final SimulationStep step;
  final AppLanguage language;
  final VoidCallback onOpenGuide;

  @override
  Widget build(BuildContext context) {
    final accent = step.stage.accentColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: accent.withValues(alpha: 0.6)),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '${step.stepNumber}/7',
                style: AppFonts.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              step.title.resolve(language),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.ui(
                language,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.25,
              ),
            ),
          ),
          const SizedBox(width: 6),
          TextButton.icon(
            onPressed: onOpenGuide,
            style: TextButton.styleFrom(
              backgroundColor: AppColors.publicKey.withValues(alpha: 0.14),
              foregroundColor: AppColors.publicKey,
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
                side: BorderSide(
                  color: AppColors.publicKey.withValues(alpha: 0.5),
                ),
              ),
            ),
            icon: const Icon(Icons.menu_book_rounded, size: 14),
            label: Text(
              AppStrings.stepGuideBtn.resolve(language),
              style: AppFonts.ui(
                language,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: AppColors.publicKey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
