import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tls_handshake/data/app_strings.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';
import 'package:tls_handshake/ui/features/simulation/controller/simulation_controller.dart';
import 'package:tls_handshake/ui/features/simulation/views/simulation_screen.dart';

void main() {
  runApp(const TlsHandshakeApp());
}

/// Root Flutter Web application for the interactive HTTPS / TLS Handshake
/// educational simulator with live Arabic (RTL) / English (LTR) switching.
class TlsHandshakeApp extends StatefulWidget {
  const TlsHandshakeApp({
    super.key,
    this.controller,
  });

  final SimulationController? controller;

  @override
  State<TlsHandshakeApp> createState() => _TlsHandshakeAppState();
}

class _TlsHandshakeAppState extends State<TlsHandshakeApp> {
  late final SimulationController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SimulationController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final language = _controller.language;
        return MaterialApp(
          title: AppStrings.appTitle.resolve(language),
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme(language: language),
          locale: language.locale,
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
          ],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: SimulationScreen(controller: _controller),
        );
      },
    );
  }
}
