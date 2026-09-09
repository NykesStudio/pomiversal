import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';

void main() {
  void finish(FocusState s, DateTime start) {
    s.start(start);
    s.sync(start.add(Duration(milliseconds: s.remainingMs)));
  }

  test('Five short sessions and one long session earn the same discovery', () {
    final short = FocusState(settings: FocusSettings(focusMinutes: 5));
    for (var i = 0; i < 5; i++) {
      final t = DateTime(2026, 9, 8, 10 + i);
      finish(short, t);
      short.skipBreak(t.add(const Duration(minutes: 5)));
    }
    final long = FocusState();
    finish(long, DateTime(2026, 9, 8, 10));
    expect(short.totalMs, long.totalMs);
    expect(short.unlocked, 2);
    expect(long.unlocked, 2);
    expect(short.completedFocus, 5);
    expect(long.completedFocus, 1);
  });
  test(
    'One-minute sessions contribute; partial work and idle days are retained',
    () {
      final s = FocusState(settings: FocusSettings(focusMinutes: 1));
      final t = DateTime(2026, 9, 8, 10);
      finish(s, t);
      expect(s.focusMsUntil(2), 24 * 60000);
      s.skipBreak(t.add(const Duration(minutes: 1)));
      s.start(t.add(const Duration(minutes: 2)));
      s.reset(t.add(const Duration(minutes: 2, seconds: 30)));
      expect(s.focusMsUntil(2), 23 * 60000 + 30000);
      final restored = FocusState.fromJson(s.toJson());
      restored.sync(t.add(const Duration(days: 10)));
      expect(restored.totalMs, 90000);
      expect(restored.completedFocus, 1);
    },
  );
  test('Legacy discoveries survive without inflating actual study time or duplicating credit', () {
    final s = FocusState.fromJson({
      'version': 2,
      'completed': 19,
      'destination': 20,
      'total': 60000,
    });
    expect(s.unlocked, 20);
    expect(s.totalMs, 60000);
    expect(s.focusMsUntil(21), 25 * 60000);
    final copy = FocusState.fromJson(s.toJson());
    expect(copy.legacyExplorationCreditMs, s.legacyExplorationCreditMs);
    finish(copy, DateTime(2026, 9, 8, 10));
    expect(copy.unlocked, 21);
    expect(copy.totalMs, 26 * 60000);
  });
  test('Native legacy import preserves all thirty coordinates', () {
    final s = FocusState()
      ..completedFocus = 30
      ..totalMs = 83000;
    s.preserveLegacyDiscoveries();
    expect(s.unlocked, 30);
    expect(s.totalMs, 83000);
  });
  test(
    'Crossing a discovery threshold does not change the active destination',
    () {
      final s = FocusState()..totalMs = 24 * 60000;
      final t = DateTime(2026, 9, 8, 10);
      s.start(t);
      s.sync(t.add(const Duration(minutes: 2)));
      expect(s.unlocked, 2);
      expect(s.sessionDestination, 1);
      expect(s.running, true);
    },
  );
  test('Weekly badges survive week changes and reloads', () {
    final s = FocusState(settings: FocusSettings(focusMinutes: 20));
    for (final day in [7, 8, 9]) {
      final t = DateTime(2026, 9, day, 10);
      finish(s, t);
      s.skipBreak(t.add(const Duration(minutes: 20)));
    }
    expect(
      s.earnedBadges,
      containsAll(['week:2026-09-07:days', 'week:2026-09-07:time']),
    );
    final copy = FocusState.fromJson(s.toJson());
    expect(copy.weekActiveDays(DateTime(2026, 9, 14)), 0);
    expect(copy.earnedBadges.length, 2);
    copy.sync(DateTime(2026, 10, 1));
    expect(copy.earnedBadges.length, 2);
  });
  test(
    'Partial minutes accumulate toward a day; boundary weeks remain separate',
    () {
      final s = FocusState(settings: FocusSettings(focusMinutes: 1));
      for (var i = 0; i < 2; i++) {
        final t = DateTime(2026, 9, 7, 10, i);
        s.start(t);
        s.reset(t.add(const Duration(seconds: 30)));
      }
      expect(s.weekActiveDays(DateTime(2026, 9, 7)), 1);
      expect(s.weekActiveDays(DateTime(2026, 9, 6)), 0);
      expect(s.earnedBadges, isEmpty);
    },
  );
  test('Post-atlas goals unlock without losing coordinates or expiring', () {
    final s = FocusState()..totalMs = 29 * FocusState.discoveryStepMs;
    expect(s.unlocked, 30);
    expect(s.deepSpaceMs, 0);
    s.totalMs += 120 * 60000;
    final copy = FocusState.fromJson(s.toJson());
    expect(copy.deepSpaceMs, 120 * 60000);
    expect(copy.unlocked, 30);
    copy.sync(DateTime(2027, 1, 1));
    expect(copy.deepSpaceMs, 120 * 60000);
  });
}
