import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/main.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';
import 'package:tls_handshake/ui/features/simulation/controller/simulation_controller.dart';
import 'package:tls_handshake/ui/features/simulation/widgets/speed_comparison_modal.dart';

void main() {
  setUpAll(() {
    AppFonts.useGoogleFonts = false;
  });

  group('SimulationController state machine', () {
    test('starts at step 1 with empty browser vault and locked server key', () {
      final controller = SimulationController();
      expect(controller.stepNumber, 1);
      expect(controller.language, AppLanguage.ar);
      expect(controller.isPaused, isFalse);
      expect(controller.playbackSpeed, 1.0);
      expect(controller.canGoPrevious, isFalse);
      expect(controller.canGoNext, isTrue);
      expect(controller.isBrowserHttps, isFalse);
      expect(controller.browserVaultItems, isEmpty);
      expect(
        controller.serverVaultItems
            .any((e) => e.id == 'server_priv_key' && e.isLocked),
        isTrue,
      );
      controller.dispose();
    });

    test('progresses vaults, pause/resume, language switch, and speed scaling',
        () {
      final controller = SimulationController();

      // Step 2: HTTPS initiated, browser still empty
      controller.nextStep();
      expect(controller.stepNumber, 2);
      expect(controller.isBrowserHttps, isTrue);
      expect(controller.browserVaultItems, isEmpty);

      // Step 3: Server sends Cert + Public Key -> enters browser vault at 0.72+
      controller.nextStep();
      expect(controller.stepNumber, 3);
      controller.updateProgress(0.8);
      expect(controller.browserVaultItems.length, 2);
      expect(
        controller.browserVaultItems.map((e) => e.primaryLabel),
        containsAll(['الشهادة الرقمية', 'المفتاح العام للخادم']),
      );

      // Switching to EN preserves step & progress and switches vault labels cleanly
      controller.setLanguage(AppLanguage.en);
      expect(controller.stepNumber, 3);
      expect(controller.stepProgress, closeTo(0.8, 0.001));
      expect(
        controller.browserVaultItems.map((e) => e.primaryLabel),
        containsAll(['Digital Certificate', "Server's Public Key"]),
      );

      // Pause/Resume and speed scaling
      controller.togglePause();
      expect(controller.isPaused, isTrue);
      controller.setPlaybackSpeed(0.5);
      expect(
        controller.scaledDuration(const Duration(milliseconds: 5000)),
        const Duration(milliseconds: 10000),
      );
      controller.togglePause();
      expect(controller.isPaused, isFalse);

      // Step 4..7 progression
      controller.nextStep();
      controller.updateProgress(0.5);
      expect(controller.isCaScanning, isTrue);
      controller.updateProgress(0.9);
      expect(controller.isBrowserVerified, isTrue);

      controller.nextStep();
      controller.updateProgress(0.10);
      expect(
        controller.browserVaultItems.map((e) => e.primaryLabel),
        contains('Common Key'),
      );

      controller.nextStep();
      controller.updateProgress(0.50);
      expect(controller.isSyncedCommonKey, isFalse);
      expect(
        controller.serverVaultItems.map((e) => e.primaryLabel),
        isNot(contains('Common Key')),
      );
      controller.updateProgress(0.75);
      expect(controller.isSyncedCommonKey, isTrue);
      expect(
        controller.serverVaultItems.map((e) => e.primaryLabel),
        contains('Common Key'),
      );

      controller.nextStep();
      expect(controller.stepNumber, 7);
      expect(controller.canGoNext, isFalse);

      controller.dispose();
    });
  });

  group('TLS Handshake UI, Pause/Resume, AR/EN & Responsive Layout', () {
    Future<SimulationController> pumpApp(
      WidgetTester tester,
      Size size,
    ) async {
      final controller = SimulationController();
      addTearDown(controller.dispose);

      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(TlsHandshakeApp(controller: controller));
      await tester.pump(const Duration(milliseconds: 50));
      return controller;
    }

    testWidgets(
        'Pause/Resume freezes animation at exact frame and Spacebar toggles it',
        (tester) async {
      final controller = await pumpApp(tester, const Size(1280, 720));

      // Advance partway through Step 1 (5600ms base duration)
      await tester.pump(const Duration(milliseconds: 2200));
      final progressBeforePause = controller.stepProgress;
      expect(progressBeforePause, greaterThan(0.25));
      expect(progressBeforePause, lessThan(0.7));

      // Click Pause button
      await tester.tap(find.text('إيقاف مؤقت'));
      await tester.pump(const Duration(milliseconds: 50));

      expect(controller.isPaused, isTrue);
      expect(find.text('متوقف مؤقتاً'), findsOneWidget);
      expect(find.text('استئناف'), findsOneWidget);

      // Advance virtual time while paused: progress must remain frozen
      await tester.pump(const Duration(milliseconds: 2500));
      expect(controller.stepProgress, closeTo(progressBeforePause, 0.001));

      // Resume with Spacebar: progress continues smoothly from paused frame
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.isPaused, isFalse);
      expect(find.text('متوقف مؤقتاً'), findsNothing);

      await tester.pump(const Duration(milliseconds: 1400));
      expect(controller.stepProgress, greaterThan(progressBeforePause + 0.15));
    });

    testWidgets(
        'toggles AR/EN without resetting step and runs all 7 steps + modal in EN',
        (tester) async {
      final controller = await pumpApp(tester, const Size(1280, 720));

      // Navigate to Step 3 in Arabic
      await tester.tap(find.text('3'));
      await tester.pump(const Duration(milliseconds: 4200));
      expect(find.text('الخطوة 3 من 7'), findsOneWidget);
      expect(find.text('المتصفح'), findsOneWidget);

      // Switch to EN via HeaderBar toggle
      await tester.tap(find.text('EN'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.language, AppLanguage.en);
      expect(controller.stepNumber, 3);
      expect(find.text('Step 3 of 7'), findsOneWidget);
      expect(find.text('Browser'), findsOneWidget);
      expect(find.text('Web Server'), findsOneWidget);
      expect(find.text('Certificate Authority (CA)'), findsOneWidget);
      expect(find.text('Eavesdropper'), findsOneWidget);

      // Confirm Directionality switched to LTR
      final dir = Directionality.of(tester.element(find.text('Step 3 of 7')));
      expect(dir, TextDirection.ltr);

      // Test speed selector 0.5x
      await tester.tap(find.text('0.5x'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(controller.playbackSpeed, 0.5);

      // Navigate to Step 7 in English and open SpeedComparisonModal
      await tester.tap(find.text('7'));
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.text('Step 7 of 7'), findsOneWidget);

      await tester.tap(find.text('Why not use Public Key for all data?'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(SpeedComparisonModal), findsOneWidget);
      expect(find.text('Common Key (Symmetric / AES)'), findsOneWidget);
      expect(find.text('Public Key (Asymmetric / RSA)'), findsOneWidget);

      await tester.tap(find.text('Got it!'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(SpeedComparisonModal), findsNothing);
    });

    testWidgets(
        'renders cleanly with zero overflows across desktop and tablet in AR and EN',
        (tester) async {
      await pumpApp(tester, const Size(1440, 900));
      await tester.tap(find.text('4'));
      await tester.pump(const Duration(milliseconds: 4200));
      expect(find.text('الخطوة 4 من 7'), findsOneWidget);

      // Switch to EN and resize to tablet 800x1024
      await tester.tap(find.text('EN'));
      await tester.pump(const Duration(milliseconds: 50));
      tester.view.physicalSize = const Size(800, 1024);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Step 4 of 7'), findsOneWidget);

      await tester.tap(find.text('6'));
      await tester.pump(const Duration(milliseconds: 4500));
      expect(find.text('Step 6 of 7'), findsOneWidget);
    });

    testWidgets(
        'renders dedicated Mobile Vertical Layout cleanly at 360x800 (AR) and 390x844 (EN)',
        (tester) async {
      // 1. Small Android phone 360x800 in Arabic (RTL)
      final controller = await pumpApp(tester, const Size(360, 800));

      expect(find.text('محاكي بروتوكول HTTPS / TLS'), findsOneWidget);
      expect(find.text('جهة التصديق (CA)'), findsOneWidget);
      expect(find.text('خادم الويب'), findsOneWidget);
      expect(find.text('المتصفح'), findsOneWidget);
      expect(find.text('المتطفل'), findsOneWidget);
      expect(find.text('شرح الخطوة'), findsOneWidget);

      // Verify vertical ordering: CA < Server < Hacker < Browser
      final caY = tester.getTopLeft(find.text('جهة التصديق (CA)')).dy;
      final serverY = tester.getTopLeft(find.text('خادم الويب')).dy;
      final hackerY = tester.getTopLeft(find.text('المتطفل')).dy;
      final browserY = tester.getTopLeft(find.text('المتصفح')).dy;
      expect(caY, lessThan(serverY));
      expect(serverY, lessThan(hackerY));
      expect(hackerY, lessThan(browserY));

      // Test Pause via mobile icon button & Spacebar resume
      await tester.tap(find.byIcon(Icons.pause_rounded));
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.isPaused, isTrue);
      expect(find.text('متوقف مؤقتاً'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.isPaused, isFalse);

      // Test speed cycler chip (1x -> 1.5x -> 0.5x)
      await tester.tap(find.text('1x'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(controller.playbackSpeed, 1.5);
      await tester.tap(find.text('1.5x'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(controller.playbackSpeed, 0.5);

      // Walk through steps 3, 4, 5, 6, 7 on 360x800 in Arabic
      for (final step in [3, 4, 5, 6, 7]) {
        await tester.tap(find.text('$step'));
        await tester.pump(const Duration(milliseconds: 2200));
        expect(find.text('$step/7'), findsOneWidget);
      }

      // Open Step Guide bottom sheet
      await tester.tap(find.text('شرح الخطوة'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('الخطوة 7 من 7'), findsAtLeastNWidgets(1));
      Navigator.of(tester.element(find.text('الخطوة 7 من 7').last)).pop();
      await tester.pump(const Duration(milliseconds: 250));

      // 2. iPhone-sized 390x844 in English (LTR)
      tester.view.physicalSize = const Size(390, 844);
      await tester.tap(find.text('EN'));
      await tester.pump(const Duration(milliseconds: 150));

      expect(controller.language, AppLanguage.en);
      expect(find.text('HTTPS / TLS Handshake Simulator'), findsOneWidget);
      expect(find.text('Step Guide'), findsOneWidget);

      for (final step in [1, 3, 4, 5, 6, 7]) {
        await tester.tap(find.text('$step'));
        await tester.pump(const Duration(milliseconds: 2200));
        expect(find.text('$step/7'), findsOneWidget);
      }
    });

    testWidgets(
        'Zoom Control Pill zooms in/out, resets smoothly, and translates tooltips',
        (tester) async {
      await pumpApp(tester, const Size(1280, 720));

      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.byTooltip('تكبير'), findsOneWidget);
      expect(find.byTooltip('تصغير'), findsOneWidget);
      expect(find.byTooltip('إعادة ضبط العرض'), findsOneWidget);

      Future<void> tapZoom(IconData icon) async {
        await tester.tap(find.byIcon(icon));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      // Zoom In -> 125%
      await tapZoom(Icons.add_rounded);
      expect(find.text('125%'), findsOneWidget);

      // Zoom Out -> 100%
      await tapZoom(Icons.remove_rounded);
      expect(find.text('100%'), findsOneWidget);

      // Zoom In twice -> 156% then Reset View -> 100%
      await tapZoom(Icons.add_rounded);
      await tapZoom(Icons.add_rounded);
      expect(find.text('156%'), findsOneWidget);

      await tapZoom(Icons.restart_alt_rounded);
      expect(find.text('100%'), findsOneWidget);

      // Switch to EN and verify localized zoom tooltips
      await tester.tap(find.text('EN'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byTooltip('Zoom In'), findsOneWidget);
      expect(find.byTooltip('Zoom Out'), findsOneWidget);
      expect(find.byTooltip('Reset View'), findsOneWidget);
    });

    testWidgets(
        'Step 5 BoxLockingMicroStage plays all 4 sequential phases before launching packet in AR and EN',
        (tester) async {
      final controller = await pumpApp(tester, const Size(1280, 720));

      // Jump to Step 5 (9200ms duration)
      await tester.tap(find.text('5'));
      await tester.pump();

      // Phase 1 (~11%): Common Key generated in Browser Vault first; box waits empty
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.text('تجهيز الصندوق المشفر'), findsOneWidget);
      expect(find.text('إنشاء المفتاح المشترك...'), findsOneWidget);
      expect(find.text('مفتاح التشفير المتماثل'), findsOneWidget);
      expect(find.text('صندوق مشفر (المفتاح المشترك)'), findsNothing);

      // Phase 2 (~30%): Common Key drops into open box
      await tester.pump(const Duration(milliseconds: 1800));
      expect(find.text('وضع المفتاح المشترك داخل الصندوق'), findsOneWidget);
      expect(find.text('صندوق مشفر (المفتاح المشترك)'), findsNothing);

      // Phase 3 (~50%): Public Key locks box; Spacebar Pause freezes Phase 3 cleanly
      await tester.pump(const Duration(milliseconds: 1800));
      expect(find.text('قفل الصندوق بالمفتاح العام للخادم'), findsOneWidget);
      expect(find.text('صندوق مشفر (المفتاح المشترك)'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.isPaused, isTrue);
      final pausedProgress = controller.stepProgress;
      await tester.pump(const Duration(milliseconds: 2000));
      expect(controller.stepProgress, closeTo(pausedProgress, 0.001));

      // Resume and advance to Phase 4 (~70%): Packet launches onto the wire
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1800));
      expect(find.text('إطلاق الصندوق المشفر عبر الشبكة'), findsOneWidget);
      expect(find.text('صندوق مشفر (المفتاح المشترك)'), findsOneWidget);

      // Switch to EN on mobile 390x844 and verify Phase 4 English labels
      tester.view.physicalSize = const Size(390, 844);
      await tester.tap(find.text('EN'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Encryption Box Stage'), findsOneWidget);
      expect(find.text('Launching encrypted box on wire'), findsOneWidget);
      expect(find.text('Enc(Common Key)'), findsOneWidget);
    });

    testWidgets(
        'Step 6 BoxUnlockingMicroStage plays all 3 mirror phases and syncs Server Vault in AR and EN',
        (tester) async {
      final controller = await pumpApp(tester, const Size(1280, 720));

      // Jump to Step 6 (8400ms duration)
      await tester.tap(find.text('6'));
      await tester.pump();

      // Phase 1 (~18%): Amber Private Key unlocks box; Server Vault does NOT have Common Key yet
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.text('فك تشفير الصندوق'), findsOneWidget);
      expect(find.text('فتح الصندوق بالمفتاح الخاص للخادم'), findsOneWidget);
      expect(controller.isSyncedCommonKey, isFalse);
      expect(find.text('تطابق المفتاح المشترك ✔'), findsNothing);

      // Phase 2 (~48%): Extracting Common Key
      await tester.pump(const Duration(milliseconds: 2500));
      expect(find.text('استخراج المفتاح المشترك'), findsOneWidget);
      expect(controller.isSyncedCommonKey, isFalse);

      // Phase 3 (~76%): Added to Server Vault & both vaults sync emerald
      await tester.pump(const Duration(milliseconds: 2400));
      expect(find.text('تمت إضافة المفتاح المشترك للخزنة'), findsOneWidget);
      expect(controller.isSyncedCommonKey, isTrue);
      expect(find.text('تطابق المفتاح المشترك ✔'), findsOneWidget);

      // Verify EN on mobile 360x800 with zero overflow
      tester.view.physicalSize = const Size(360, 800);
      await tester.tap(find.text('EN'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Decryption Box Stage'), findsOneWidget);
      expect(find.text('Common Key added to vault'), findsOneWidget);
      expect(find.text('Common Key Synced ✔'), findsOneWidget);
    });
  });
}
