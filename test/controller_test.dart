import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';
import 'package:kozmik_pomodoro/services/focus_controller.dart';
import 'package:kozmik_pomodoro/services/store.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Start persists deadline, pause cancels notification, resume schedules anew', () async {
    var time = DateTime(2026, 9, 7, 12);
    final alerts = FakeNotifications();
    final store = MemoryStore(
      FocusState(settings: FocusSettings(notifications: true)),
    );
    final c = FocusController(
      store: store,
      notifications: alerts,
      now: () => time,
      automaticTick: false,
    );
    addTearDown(c.dispose);
    await c.initialize();
    await c.toggle();
    expect(store.data['deadline'], isNotNull);
    expect(alerts.scheduled, c.state.deadline);
    time = time.add(const Duration(seconds: 20));
    await c.toggle();
    expect(alerts.scheduled, isNull);
    expect(store.data['deadline'], isNull);
    expect(c.state.totalMs, 20000);
    time = time.add(const Duration(hours: 1));
    await c.toggle();
    expect(alerts.scheduled, time.add(const Duration(seconds: 1480)));
  });
  test('Cold start after a finished deadline records exactly one completed session', () async {
    final time = DateTime(2026, 9, 7, 12);
    final initial = FocusState()..start(time);
    final store = MemoryStore(initial);
    final c = FocusController(
      store: store,
      notifications: FakeNotifications(),
      now: () => time.add(const Duration(hours: 4)),
      automaticTick: false,
    );
    addTearDown(c.dispose);
    await c.initialize();
    expect(c.state.history.length, 1);
    expect(c.state.totalMs, 1500000);
    final c2 = FocusController(
      store: store,
      notifications: FakeNotifications(),
      now: () => time.add(const Duration(hours: 5)),
      automaticTick: false,
    );
    addTearDown(c2.dispose);
    await c2.initialize();
    expect(c2.state.history.length, 1);
    expect(c2.state.completedFocus, 1);
  });
  test(
    'Denied notification permission does not block settings or timer',
    () async {
      final alerts = FakeNotifications()..allowed = false;
      final c = FocusController(
        store: MemoryStore(FocusState()),
        notifications: alerts,
        automaticTick: false,
      );
      addTearDown(c.dispose);
      await c.initialize();
      expect(alerts.requested, 0);
      final granted = await c.updateSettings(
        FocusSettings(focusMinutes: 30, notifications: true),
      );
      expect(granted, false);
      expect(c.state.settings.notifications, false);
      expect(c.state.remainingMs, 30 * 60000);
      await c.toggle();
      expect(c.state.running, true);
    },
  );
  test('Save failures are visible and can be retried', () async {
    final store = MemoryStore(FocusState());
    final c = FocusController(
      store: store,
      notifications: FakeNotifications(),
      automaticTick: false,
    );
    addTearDown(c.dispose);
    await c.initialize();
    store.fail = true;
    await c.toggle();
    expect(c.error, isNotNull);
    store.fail = false;
    await c.retrySave();
    expect(c.error, isNull);
    expect(store.data['deadline'], isNotNull);
  });
  test(
    'Legacy save retains progress, total and zero-padded daily date',
    () async {
      SharedPreferences.setMockInitialValues({
        'tamamlananSeviye': 6,
        'prestijSeviyesi': 1,
        'toplamOdaklanilanSaniye': 7200,
        'bugunOdaklanilanSaniye': 1200,
        'son_kayit_gun': '2026-9-7',
        'suankiModIndex': 0,
        'kalanSaniye': 300,
      });
      final s = await PreferencesStore().load();
      expect(s.completedFocus, 35);
      expect(s.totalMs, 7200000);
      expect(s.dailyMs['2026-09-07'], 1200000);
      expect(s.remainingSeconds, 300);
      expect(s.running, false);
    },
  );
  test('Corrupt saved JSON is not silently overwritten', () async {
    SharedPreferences.setMockInitialValues({
      PreferencesStore.storageKey: '{invalid',
    });
    final c = FocusController(
      store: PreferencesStore(),
      notifications: FakeNotifications(),
      automaticTick: false,
    );
    addTearDown(c.dispose);
    await c.initialize();
    expect(c.loaded, false);
    expect(c.error, isNotNull);
    final p = await SharedPreferences.getInstance();
    expect(p.getString(PreferencesStore.storageKey), '{invalid');
  });
}
