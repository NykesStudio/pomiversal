import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:kozmik_pomodoro/data/journey_summary.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';
import 'package:kozmik_pomodoro/main.dart';
import 'package:kozmik_pomodoro/services/focus_controller.dart';
import 'package:kozmik_pomodoro/ui/discovery_arrival.dart';

import 'helpers.dart';

void main() {
  test(
    'Older saves preserve cinematic default and new preferences persist',
    () {
      expect(FocusSettings.fromJson({}).arrivalStyle, 2);
      for (final style in [0, 1, 2]) {
        final settings = FocusSettings(arrivalStyle: style);
        expect(FocusSettings.fromJson(settings.toJson()).arrivalStyle, style);
      }
    },
  );
  test('Week summary uses calendar week, including year boundary', () {
    final s = FocusState();
    s.dailySessions.addAll({
      '2025-12-28': 20,
      '2025-12-29': 2,
      '2026-01-01': 1,
      '2026-01-02': 9,
    });
    s.dailyMs.addAll({'2025-12-29': 3000000, '2026-01-01': 1500000});
    final summary = journeySummary(s, DateTime(2026, 1, 1));
    expect(summary, contains('3 keşfi'));
    expect(summary, contains('2 farklı günde'));
    expect(summary, contains('75 dakika'));
  });
  for (final style in [0, 1]) {
    testWidgets('Arrival style $style controls the actual entrance', (
      tester,
    ) async {
      final controller = FocusController(
        store: MemoryStore(
          FocusState(settings: FocusSettings(arrivalStyle: style)),
        ),
        notifications: FakeNotifications(),
        automaticTick: false,
      );
      await controller.initialize();
      addTearDown(controller.dispose);
      await tester.pumpWidget(AethelApp(controller: controller));
      await tester.pump();
      await tester.pump();
      if (style == 0) {
        expect(find.byType(DiscoveryArrival), findsNothing);
      } else {
        expect(find.byType(DiscoveryArrival), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 1850));
        await tester.pump();
        expect(find.byType(DiscoveryArrival), findsNothing);
      }
      await controller.toggle();
      await tester.pump();
      expect(find.text('BUGÜNKÜ YOLCULUK'), findsNothing);
      expect(find.byKey(const Key('toggle-timer')), findsOneWidget);
    });
  }
}
