import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';
import 'package:kozmik_pomodoro/ui/journey_goals.dart';
import 'package:kozmik_pomodoro/ui/theme.dart';

void main() {
  for (final compact in [false, true]) {
    testWidgets('Journal goals remain accessible, compact=$compact', (
      tester,
    ) async {
      tester.view.physicalSize = compact
          ? const Size(320, 568)
          : const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final font = FontLoader('SpaceGrotesk')
        ..addFont(rootBundle.load('assets/fonts/SpaceGrotesk.ttf'));
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await font.load();
      await icons.load();
      final state = FocusState()
        ..totalMs = 29 * FocusState.discoveryStepMs + 120 * 60000
        ..earnedBadges.addAll(['week:2026-09-07:days', 'week:2026-09-07:time'])
        ..dailyMs.addAll({
          '2026-09-07': 20 * 60000,
          '2026-09-08': 20 * 60000,
          '2026-09-09': 20 * 60000,
        });
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
            theme: aethelTheme(),
            home: MediaQuery(
              data: MediaQueryData(
                textScaler: TextScaler.linear(compact ? 2 : 1),
              ),
              child: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: JourneyGoals(state: state, now: DateTime(2026, 9, 9)),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.text('3 / 3 gün · Bir günde en az 1 dakika odak yeterli.'),
        findsOneWidget,
      );
      if (!compact && const bool.fromEnvironment('GENERATE_PREVIEWS')) {
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('onizlemeler/13-yolculuk-hedefleri.png')
              .writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.ensureVisible(find.text('2 kalıcı haftalık rozet'));
      await tester.tap(find.text('2 kalıcı haftalık rozet'));
      await tester.pumpAndSettle();
      expect(find.text('2026-09-07 haftası'), findsNWidgets(2));
      await tester.ensureVisible(find.text('Evrenin yol arkadaşı'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.text(
          'Yeni bir ufuk için acele etmedin. Küçük adımlarını bir araya getirdin.',
        ),
        findsOneWidget,
      );
    });
  }
}
