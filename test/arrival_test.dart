import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/main.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';
import 'package:kozmik_pomodoro/services/focus_controller.dart';
import 'package:kozmik_pomodoro/ui/discovery_arrival.dart';

import 'helpers.dart';

void main() {
  Future<FocusController> mount(
    WidgetTester tester, {
    bool reduced = false,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = FocusController(
      store: MemoryStore(
        FocusState(settings: FocusSettings(reduceMotion: reduced)),
      ),
      notifications: FakeNotifications(),
      automaticTick: false,
    );
    await c.initialize();
    addTearDown(c.dispose);
    await tester.pumpWidget(AethelApp(controller: c));
    await tester.pump();
    await tester.pump(); // Prime the first animation tick before measuring its duration.
    return c;
  }

  testWidgets('Arrival finishes once; ordinary ticks do not replay it', (
    tester,
  ) async {
    final c = await mount(tester);
    expect(find.byType(DiscoveryArrival), findsOneWidget);
    await tester.pump(DiscoveryArrival.duration);
    // Completion status is delivered on the frame after the exact endpoint.
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(DiscoveryArrival), findsNothing);
    c.tick();
    await tester.pump();
    expect(find.byType(DiscoveryArrival), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Arrival can be skipped without changing time or discoveries', (
    tester,
  ) async {
    final c = await mount(tester);
    await tester.tap(find.byKey(const Key('skip-arrival')));
    await tester.pump();
    expect(find.byType(DiscoveryArrival), findsNothing);
    expect(c.state.unlocked, 1);
    expect(c.state.remainingSeconds, 1500);
  });
  testWidgets('Reduced motion bypasses the arrival', (tester) async {
    await mount(tester, reduced: true);
    expect(find.byType(DiscoveryArrival), findsNothing);
  });
  testWidgets(
    'New planet is introduced when returning from the transfer break',
    (tester) async {
      final c = await mount(tester);
      await tester.tap(find.byKey(const Key('skip-arrival')));
      await tester.pump();
      c.state.start(DateTime(2026, 9, 7, 12));
      c.state.sync(DateTime(2026, 9, 7, 12, 25));
      c.tick();
      await tester.pump();
      expect(find.byType(DiscoveryArrival), findsNothing);
      await c.skipBreak();
      await tester.pump();
      await tester.pump();
      expect(find.byType(DiscoveryArrival), findsOneWidget);
      expect(
        tester
            .widget<DiscoveryArrival>(find.byType(DiscoveryArrival))
            .body
            .isim,
        'Sagittarius A*',
      );
    },
  );
  testWidgets(
    'Portrait and landscape arrival frames render without clipping errors',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final item in {
        'SpaceGrotesk': 'assets/fonts/SpaceGrotesk.ttf',
        'SpaceMono': 'assets/fonts/SpaceMono-Regular.ttf',
        'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
      }.entries) {
        await (FontLoader(
          item.key,
        )..addFont(rootBundle.load(item.value))).load();
      }
      final c = FocusController(
        store: MemoryStore(
          FocusState()
            ..completedFocus = 2
            ..totalMs = 50 * 60000
            ..sessionDestination = 3,
        ),
        notifications: FakeNotifications(),
        automaticTick: false,
      );
      await c.initialize();
      addTearDown(c.dispose);
      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: AethelApp(controller: c),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      Future<void> capture(String name) async {
        expect(tester.takeException(), isNull);
        if (!const bool.fromEnvironment('GENERATE_PREVIEWS')) return;
        await tester.runAsync(() async {
          final boundary =
              boundaryKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('onizlemeler/$name.png')
              .writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }

      await capture('08-gezegen-girisi');
      await tester.pump(const Duration(milliseconds: 3300));
      await capture('09-gezegen-yerlesmesi');
      tester.view.physicalSize = const Size(844, 390);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      expect(find.byType(DiscoveryArrival), findsNothing);
    },
  );
}
