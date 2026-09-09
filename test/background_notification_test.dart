import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';
import 'package:kozmik_pomodoro/services/focus_controller.dart';

import 'helpers.dart';

class CountingNotifications extends FakeNotifications {
  int cancelled = 0;
  @override
  Future<void> cancel() async {
    cancelled++;
    await super.cancel();
  }
}

void main() {
  for (final mode in SessionMode.values) {
    test(
      'Background $mode completion keeps native notification until return',
      () async {
        var now = DateTime(2026, 9, 8, 12);
        final state = FocusState(settings: FocusSettings(notifications: true))
          ..mode = mode;
        state.remainingMs = state.sessionDurationMs = 60000;
        final alerts = CountingNotifications();
        final controller = FocusController(
          store: MemoryStore(state),
          notifications: alerts,
          automaticTick: false,
          now: () => now,
        );
        addTearDown(controller.dispose);
        await controller.initialize();
        await controller.toggle();
        controller.lifecycle(foreground: false);
        final before = alerts.cancelled;
        now = now.add(const Duration(seconds: 61));
        controller.tick();
        await Future<void>.delayed(Duration.zero);
        expect(controller.state.running, false);
        expect(controller.completionSerial, 1);
        expect(alerts.cancelled, before);
        controller.tick();
        await Future<void>.delayed(Duration.zero);
        expect(alerts.cancelled, before);
        controller.lifecycle(foreground: true);
        await Future<void>.delayed(Duration.zero);
        expect(alerts.cancelled, before + 1);
      },
    );
  }
}
