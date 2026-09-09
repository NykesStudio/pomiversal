import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/data/break_story.dart';
import 'package:kozmik_pomodoro/data/catalog.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';
import 'package:kozmik_pomodoro/main.dart';
import 'package:kozmik_pomodoro/services/focus_controller.dart';
import 'package:kozmik_pomodoro/ui/cosmic_scene.dart';

import 'helpers.dart';

void main() {
  for (final count in [1, 4]) {
    testWidgets('Trip $count returns home and keeps its story on reload', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var now = DateTime(2026, 9, 8, 10);
      final state = FocusState(settings: FocusSettings(reduceMotion: true));
      for (var i = 0; i < count; i++) {
        state.start(now);
        now = now.add(const Duration(minutes: 25));
        state.sync(now);
        if (i < count - 1) state.skipBreak(now);
      }
      final story = returnHomeMessage(state);
      final motivation = breakMotivation(state);
      expect(story, contains(katalog[count - 1].isim));
      expect(story, contains(count == 4 ? '15 dakika' : '5 dakika'));
      final controller = FocusController(
        store: MemoryStore(state),
        notifications: FakeNotifications(),
        now: () => now,
        automaticTick: false,
      );
      await controller.initialize();
      addTearDown(controller.dispose);
      await tester.pumpWidget(AethelApp(controller: controller));
      await tester.pumpAndSettle();
      expect(find.text('Dünya · Evimiz'), findsOneWidget);
      expect(tester.widget<CosmicScene>(find.byType(CosmicScene)).body, dunya);
      expect(find.text(story), findsOneWidget);
      expect(find.text(motivation), findsOneWidget);
      await controller.toggle();
      now = now.add(const Duration(seconds: 2));
      controller.tick();
      await tester.pumpAndSettle();
      expect(find.text(motivation), findsOneWidget);
      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      now = now.add(const Duration(minutes: 15));
      controller.tick();
      await tester.pumpAndSettle();
      expect(controller.state.mode, SessionMode.focus);
      expect(
        tester.widget<CosmicScene>(find.byType(CosmicScene)).body,
        katalog[count],
      );
      await controller.toggle();
      now = now.add(const Duration(minutes: 25));
      controller.tick();
      await tester.pumpAndSettle();
      expect(breakMotivation(controller.state), isNot(motivation));
      expect(find.text('Dünya · Evimiz'), findsOneWidget);
    });
  }
}
