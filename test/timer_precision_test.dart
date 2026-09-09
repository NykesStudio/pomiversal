import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';

void main() {
  for (final mode in SessionMode.values) {
    test(
      '${mode.name} completes despite fractional milliseconds in every tick',
      () {
        final s = FocusState(settings: FocusSettings(focusMinutes: 1));
        s.mode = mode;
        s.remainingMs = 60000;
        s.sessionDurationMs = 60000;
        final start = DateTime(2026, 9, 7, 12, 0, 0, 0, 345);
        s.start(start);
        SessionMode? finished;
        for (var i = 1; i <= 70; i++) {
          finished ??= s.sync(start.add(Duration(microseconds: i * 1000101)));
        }
        expect(finished, mode);
        expect(s.running, false);
        expect(
          s.mode,
          mode == SessionMode.focus
              ? SessionMode.shortBreak
              : SessionMode.focus,
        );
        expect(s.totalMs, mode == SessionMode.focus ? 60000 : 0);
        expect(s.history.length, mode == SessionMode.focus ? 1 : 0);
      },
    );
  }
  test('Many jittered real-clock-like ticks count exactly 25 minutes', () {
    for (var seed = 0; seed < 12; seed++) {
      final s = FocusState();
      final random = Random(seed);
      final start = DateTime(2026, 9, 7, 12, 0, 0, 0, 193);
      s.start(start);
      var now = start;
      while (s.running) {
        now = now.add(Duration(microseconds: 250000 + random.nextInt(1800000)));
        s.sync(now);
        expect(now.difference(start).inSeconds, lessThan(1503));
      }
      expect(s.totalMs, 1500000);
      expect(s.history.single.focusMs, 1500000);
      expect(s.dailyMs.values.reduce((a, b) => a + b), s.totalMs);
    }
  });
  test('A previously stuck v2 save recovers once at its expired deadline', () {
    final start = DateTime(2026, 9, 7, 12);
    final s = FocusState(settings: FocusSettings(focusMinutes: 1))
      ..start(start);
    s.remainingMs = 6;
    s.totalMs = 59994;
    s.dailyMs[dayKey(start)] = 59994;
    s.accountedAt = s.deadline;
    final restored = FocusState.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    expect(
      restored.sync(start.add(const Duration(seconds: 70))),
      SessionMode.focus,
    );
    expect(restored.totalMs, 60000);
    expect(restored.sync(start.add(const Duration(seconds: 80))), isNull);
    expect(restored.history.length, 1);
  });
  test(
    'Sub-millisecond ticks and midnight preserve the sum of daily totals',
    () {
      final start = DateTime(2026, 9, 7, 23, 59, 30, 0, 777);
      final s = FocusState(settings: FocusSettings(focusMinutes: 1))
        ..start(start);
      for (var i = 1; i < 30000; i++) {
        s.sync(start.add(Duration(microseconds: i * 500)));
      }
      s.sync(start.add(const Duration(seconds: 60)));
      expect(s.totalMs, 60000);
      expect(s.dailyMs.values.reduce((a, b) => a + b), 60000);
      expect(s.running, false);
    },
  );
}
