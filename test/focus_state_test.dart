import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';

void main() {
  final start = DateTime(2026, 9, 7, 12);
  FocusState quick() => FocusState(settings: FocusSettings(focusMinutes: 1));

  test('The final second is credited before switching to a break', () {
    final s = quick()..start(start);
    s.sync(start.add(const Duration(seconds: 59)));
    expect(s.totalMs, 59000);
    expect(s.sync(start.add(const Duration(minutes: 1))), SessionMode.focus);
    expect(s.totalMs, 60000);
    expect(s.history.single.focusMs, 60000);
    expect(s.completedFocus, 1);
    expect(s.mode, SessionMode.shortBreak);
    expect(s.running, false);
    expect(s.unlocked, 1);
  });

  test(
    'Delayed ticks account actual elapsed time instead of callback count',
    () {
      final s = quick()..start(start);
      s.sync(start.add(const Duration(seconds: 17, milliseconds: 250)));
      expect(s.remainingMs, 42750);
      expect(s.totalMs, 17250);
    },
  );

  test('Returning hours later only completes the session that was started', () {
    final s = quick()..start(start);
    s.sync(start.add(const Duration(hours: 9)));
    expect(s.totalMs, 60000);
    expect(s.completedFocus, 1);
    expect(s.mode, SessionMode.shortBreak);
    expect(s.remainingMs, 300000);
    expect(s.running, false);
  });

  test('Deadline and accounted cursor survive process recreation without double credit', () {
    final s = quick()..start(start);
    s.sync(start.add(const Duration(seconds: 10)));
    final restored = FocusState.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    restored.sync(start.add(const Duration(seconds: 40)));
    expect(restored.totalMs, 40000);
    expect(restored.remainingSeconds, 20);
    restored.sync(start.add(const Duration(seconds: 80)));
    restored.sync(start.add(const Duration(seconds: 90)));
    expect(restored.totalMs, 60000);
    expect(restored.history.length, 1);
  });

  test(
    'Pause preserves fractional seconds and excludes the paused interval',
    () {
      final s = quick()..start(start);
      s.pause(start.add(const Duration(milliseconds: 10450)));
      s.sync(start.add(const Duration(hours: 2)));
      expect(s.totalMs, 10450);
      final resume = start.add(const Duration(hours: 2));
      s.start(resume);
      s.sync(resume.add(const Duration(milliseconds: 49550)));
      expect(s.totalMs, 60000);
      expect(s.history.single.focusMs, 60000);
    },
  );

  test('A midnight-spanning session is split across local calendar dates', () {
    final midnightStart = DateTime(2026, 9, 7, 23, 59, 30);
    final s = quick()..start(midnightStart);
    s.sync(midnightStart.add(const Duration(minutes: 1)));
    expect(s.dailyMs['2026-09-07'], 30000);
    expect(s.dailyMs['2026-09-08'], 30000);
    expect(s.todayMs(DateTime(2026, 9, 9)), 0);
    expect(s.dailySessions['2026-09-08'], 1);
  });

  test('Pause over midnight does not allocate the paused interval', () {
    final t = DateTime(2026, 9, 7, 23, 59, 40);
    final s = quick()..start(t);
    s.pause(t.add(const Duration(seconds: 10)));
    final resume = DateTime(2026, 9, 8, 8);
    s.start(resume);
    s.sync(resume.add(const Duration(seconds: 50)));
    expect(s.dailyMs['2026-09-07'], 10000);
    expect(s.dailyMs['2026-09-08'], 50000);
  });

  test('Reset keeps actual focus time but awards no discovery', () {
    final s = quick()..start(start);
    s.reset(start.add(const Duration(seconds: 20)));
    expect(s.totalMs, 20000);
    expect(s.completedFocus, 0);
    expect(s.unlocked, 1);
    expect(s.history.single.completed, false);
    expect(s.history.single.focusMs, 20000);
    expect(s.remainingMs, 60000);
  });

  test('Fourth completed focus earns a long break; breaks add no focus', () {
    final s = quick();
    var t = start;
    for (var i = 0; i < 4; i++) {
      s.start(t);
      t = t.add(const Duration(minutes: 1));
      s.sync(t);
      if (i < 3) s.skipBreak(t);
    }
    expect(s.mode, SessionMode.longBreak);
    expect(s.remainingMs, 15 * 60000);
    s.start(t);
    s.sync(t.add(const Duration(minutes: 15)));
    expect(s.totalMs, 4 * 60000);
    expect(s.mode, SessionMode.focus);
  });

  test('Settings never change an active or paused session duration', () {
    final s = quick()..start(start);
    s.sync(start.add(const Duration(seconds: 10)));
    s.updateSettings(FocusSettings(focusMinutes: 50, shortMinutes: 8));
    expect(s.sessionDurationMs, 60000);
    expect(s.remainingMs, 50000);
    s.pause(start.add(const Duration(seconds: 10)));
    s.updateSettings(FocusSettings(focusMinutes: 40, shortMinutes: 7));
    expect(s.remainingMs, 50000);
    s.start(start.add(const Duration(seconds: 20)));
    s.sync(start.add(const Duration(seconds: 70)));
    expect(s.remainingMs, 7 * 60000);
    s.skipBreak(start.add(const Duration(seconds: 71)));
    expect(s.remainingMs, 40 * 60000);
  });

  test('Unused timer receives new settings immediately', () {
    final s = quick();
    s.updateSettings(FocusSettings(focusMinutes: 45));
    expect(s.remainingMs, 45 * 60000);
  });

  test('Backward system clock preserves remaining time', () {
    final s = quick()..start(start);
    s.sync(start.add(const Duration(seconds: 10)));
    s.sync(start.subtract(const Duration(hours: 1)));
    expect(s.remainingMs, 50000);
    expect(s.totalMs, 10000);
  });

  test('Starting twice does not push the deadline', () {
    final s = quick()..start(start);
    s.start(start.add(const Duration(seconds: 20)));
    expect(s.deadline, start.add(const Duration(minutes: 1)));
  });

  test('All thirty discoveries stay unlocked after a prestige cycle', () {
    final s = quick()
      ..completedFocus = 29
      ..totalMs = 29 * FocusState.discoveryStepMs;
    s.start(start);
    s.sync(start.add(const Duration(minutes: 1)));
    expect(s.unlocked, 30);
    expect(s.prestige, 1);
  });

  test('Malformed numeric settings and save fields are bounded', () {
    final s = FocusState.fromJson({
      'settings': {'focus': -1, 'short': 999},
      'mode': 999,
      'remaining': -100,
      'duration': -50,
      'completed': -3,
    });
    expect(s.settings.focusMinutes, 1);
    expect(s.settings.shortMinutes, 30);
    expect(s.remainingMs, greaterThan(0));
    expect(s.unlocked, 1);
  });
}
