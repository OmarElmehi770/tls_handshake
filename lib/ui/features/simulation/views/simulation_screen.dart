import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';
import 'package:tls_handshake/ui/features/simulation/controller/simulation_controller.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/control_bar.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/explanation_panel.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/header_bar.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/speed_comparison_modal.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/stage_canvas.dart';

/// Main interactive screen hosting the TLS Handshake simulation, explanation
/// panel, control bar, and global Spacebar/keyboard shortcuts.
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

  bool _onHardwareKey(KeyEvent event) {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return false;
    }

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) {
        _controller.togglePause();
      }
      // Consume repeat/up events so focused buttons do not trigger on Spacebar.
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

            return Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HeaderBar(
                    currentStep: step,
                    language: language,
                    onLanguageChanged: _controller.setLanguage,
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWideDesktop = constraints.maxWidth >= 960 &&
                            constraints.maxHeight >= 480;

                        if (isWideDesktop) {
                          final panelWidth =
                              (constraints.maxWidth * 0.29).clamp(320.0, 385.0);
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                width: panelWidth,
                                child: ExplanationPanel(
                                  step: step,
                                  stepProgress: _controller.stepProgress,
                                  language: language,
                                  onOpenSpeedComparison: _openSpeedComparison,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: StageCanvas(
                                  controller: _controller,
                                  ambientValue: ambient,
                                  onOpenSpeedComparison: _openSpeedComparison,
                                ),
                              ),
                            ],
                          );
                        }

                        // Tablet / compact vertical layout
                        return SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                height: 540,
                                child: StageCanvas(
                                  controller: _controller,
                                  ambientValue: ambient,
                                  onOpenSpeedComparison: _openSpeedComparison,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ExplanationPanel(
                                step: step,
                                stepProgress: _controller.stepProgress,
                                language: language,
                                onOpenSpeedComparison: _openSpeedComparison,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  ControlBar(controller: _controller),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
