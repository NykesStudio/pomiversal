import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';
import 'package:kozmik_pomodoro/services/focus_controller.dart';

import 'helpers.dart';

void main() {
  for (final mode in SessionMode.values) {
    test(
      'Real periodic timer finishes ${mode.name} without manual ticks',
      () async {
        final s = FocusState()
          ..mode = mode
          ..remainingMs = 1200
          ..sessionDurationMs = 1200;
        final c = FocusController(
          store: MemoryStore(s),
          notifications: FakeNotifications(),
        );
        addTearDown(c.dispose);
        await c.initialize();
        await c.toggle();
        await Future<void>.delayed(const Duration(milliseconds: 2300));
        expect(c.state.running, false);
        expect(
          c.state.mode,
          mode == SessionMode.focus
              ? SessionMode.shortBreak
              : SessionMode.focus,
        );
        expect(c.completionSerial, 1);
        expect(c.state.totalMs, mode == SessionMode.focus ? 1200 : 0);
      },
    );
  }
}
