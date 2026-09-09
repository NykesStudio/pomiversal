import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/main.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';
import 'package:kozmik_pomodoro/services/focus_controller.dart';

import 'helpers.dart';

Future<FocusController> setup(
  WidgetTester tester,
  Size size, {
  double scale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final controller = FocusController(
    store: MemoryStore(FocusState(settings: FocusSettings(reduceMotion: true))),
    notifications: FakeNotifications(),
    automaticTick: false,
  );
  await controller.initialize();
  addTearDown(controller.dispose);
  await tester.pumpWidget(AethelApp(controller: controller));
  if (scale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(844, 390),
    const Size(1024, 768),
  ]) {
    testWidgets(
      'Main, atlas, journal and settings fit ${size.width}x${size.height}',
      (tester) async {
        await setup(tester, size);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byKey(const Key('toggle-timer')));
        await tester.tap(find.byKey(const Key('toggle-timer')));
        await tester.pumpAndSettle();
        expect(find.text('Duraklat'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Atlas'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Günlük'));
        await tester.pumpAndSettle();
        expect(find.text('Yolculuk günlüğü'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip('Süreler ve ayarlar'));
        await tester.pumpAndSettle();
        expect(find.text('Kendi ritmini bul'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('Large text remains usable on a small phone', (tester) async {
    await setup(tester, const Size(320, 568), scale: 2);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const Key('toggle-timer')));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Atlas'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Günlük'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Previewing a locked body does not award a discovery or reset timer',
    (tester) async {
      final controller = await setup(tester, const Size(390, 844));
      await controller.toggle();
      final deadline = controller.state.deadline;
      await tester.tap(find.text('Atlas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sagittarius A*'));
      await tester.pumpAndSettle();
      expect(controller.state.unlocked, 1);
      expect(controller.state.deadline, deadline);
      expect(controller.state.running, true);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Reset cancellation preserves running session', (tester) async {
    final controller = await setup(tester, const Size(390, 844));
    await tester.ensureVisible(find.byKey(const Key('toggle-timer')));
    await tester.tap(find.byKey(const Key('toggle-timer')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sıfırla'));
    await tester.tap(find.text('Sıfırla'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(controller.state.running, true);
  });
}
