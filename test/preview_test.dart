import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/main.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';
import 'package:kozmik_pomodoro/services/focus_controller.dart';

import 'helpers.dart';

void main() {
  testWidgets('Render actual Flutter screens with bundled fonts', (
    tester,
  ) async {
    tester.view.physicalSize = (const bool.fromEnvironment('STORE_ASSETS')
        ? const Size(360, 640)
        : const Size(390, 844));
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final grotesk = FontLoader('SpaceGrotesk')
      ..addFont(rootBundle.load('assets/fonts/SpaceGrotesk.ttf'));
    final mono = FontLoader('SpaceMono')
      ..addFont(rootBundle.load('assets/fonts/SpaceMono-Regular.ttf'));
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    await grotesk.load();
    await mono.load();
    var time = DateTime(2026, 9, 7, 10);
    final state = FocusState(settings: FocusSettings(reduceMotion: true));
    for (var i = 0; i < 2; i++) {
      state.start(time);
      time = time.add(const Duration(minutes: 25));
      state.sync(time);
      state.skipBreak(time);
    }
    final controller = FocusController(
      store: MemoryStore(state),
      notifications: FakeNotifications(),
      now: () => time,
      automaticTick: false,
    );
    await controller.initialize();
    addTearDown(controller.dispose);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: AethelApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> capture(String name) async {
      expect(tester.takeException(), isNull);
      if (!const bool.fromEnvironment('GENERATE_PREVIEWS')) return;
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(
          pixelRatio: const bool.fromEnvironment('STORE_ASSETS') ? 3 : 2,
        );
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('onizlemeler/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    await capture('01-odak');
    await tester.tap(find.text('Atlas'));
    await tester.pumpAndSettle();
    await capture('02-atlas');
    await tester.tap(find.text('Günlük'));
    await tester.pumpAndSettle();
    await capture('03-gunluk');
    await tester.tap(find.text('Odak'));
    await tester.pumpAndSettle();
    await controller.toggle();
    await tester.pumpAndSettle();
    await capture('10-sade-odak');
    time = time.add(const Duration(minutes: 25));
    controller.tick();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await capture('04-mola');
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    await capture('05-yatay');
    tester.view.physicalSize = (const bool.fromEnvironment('STORE_ASSETS')
        ? const Size(360, 640)
        : const Size(390, 844));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Atlas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dünya'));
    await tester.pumpAndSettle();
    await capture('07-dunya');
  });
}
