import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:kozmik_pomodoro/main.dart';
import 'package:kozmik_pomodoro/data/catalog.dart';
import 'package:kozmik_pomodoro/data/break_story.dart';
import 'package:kozmik_pomodoro/domain/focus_state.dart';
import 'package:kozmik_pomodoro/l10n/language.dart';
import 'package:kozmik_pomodoro/l10n/catalog_en.dart';
import 'package:kozmik_pomodoro/services/focus_controller.dart';
import 'package:kozmik_pomodoro/services/notifications.dart';

import 'helpers.dart';

void main() {
  tearDown(() => AppLanguage.instance.configure('tr'));
  testWidgets('System locale, unsupported fallback and explicit override', (
    tester,
  ) async {
    tester.platformDispatcher.localeTestValue = const Locale('en', 'US');
    AppLanguage.instance.configure('system');
    expect(dunya.isim, 'Earth');
    AppLanguage.instance.configure('tr');
    expect(dunya.isim, 'Dünya');
    tester.platformDispatcher.localeTestValue = const Locale('de');
    AppLanguage.instance.configure('system');
    expect(dunya.isim, 'Earth');
    tester.platformDispatcher.localeTestValue = const Locale('tr');
    AppLanguage.instance.configure('system');
    expect(dunya.isim, 'Dünya');
    expect(FocusSettings.fromJson({}).language, 'system');
    expect(FocusSettings.fromJson({'language': 'bad'}).language, 'system');
  });

  test('Every Atlas entry and twelve break stories have English content', () {
    AppLanguage.instance.configure('en');
    expect(englishCatalog.length, 31);
    for (final body in [dunya, ...katalog]) {
      expect(englishCatalog[body.seviyeNo]!.length, 6);
      expect(body.aciklama, isNotEmpty);
      expect(body.yolculukNotu, isNotEmpty);
      expect(body.aciklama, isNot(contains('gezegen')));
    }
    expect(katalog[9].bilgiDurumu, 'Fiction');
    expect(katalog[12].bilgiDurumu, 'Research model');
    final state = FocusState();
    final stories = <String>{};
    for (var i = 1; i <= 12; i++) {
      state.completedFocus = i;
      stories.add(breakMotivation(state));
    }
    expect(stories.length, 12);
    expect(returnHomeMessage(state), contains('Welcome back to Earth'));
  });

  testWidgets(
    'Saving a language preserves a running session and survives reload',
    (tester) async {
      final store = MemoryStore(
        FocusState(
          settings: FocusSettings(
            language: 'tr',
            reduceMotion: true,
            notifications: true,
          ),
        ),
      );
      final alerts = FakeNotifications();
      final time = DateTime(2026, 9, 9, 10);
      final c = FocusController(
        store: store,
        notifications: alerts,
        now: () => time,
        automaticTick: false,
      );
      await c.initialize();
      addTearDown(c.dispose);
      await c.toggle();
      final end = c.state.deadline;
      await tester.pumpWidget(AethelApp(controller: c));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Süreler ve ayarlar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language-en')));
      await tester.ensureVisible(find.text('Ayarları kaydet'));
      await tester.tap(find.text('Ayarları kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Focus'), findsOneWidget);
      expect(find.text('Pause'), findsOneWidget);
      expect(c.state.deadline, end);
      expect(alerts.scheduled, end);
      expect(c.state.totalMs, 0);
      expect((await store.load()).settings.language, 'en');
      expect(find.byTooltip('Timers and settings'), findsOneWidget);
    },
  );

  testWidgets('Android scheduled alerts carry the selected language', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return [
            'initialize',
            'areNotificationsEnabled',
            'canScheduleExactNotifications',
          ].contains(call.method)
          ? true
          : null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final service = LocalSessionNotifications();
    AppLanguage.instance.configure('en');
    await service.schedule(
      DateTime.now().add(const Duration(minutes: 5)),
      focus: true,
    );
    final en =
        calls.lastWhere((c) => c.method == 'zonedSchedule').arguments as Map;
    expect(en['title'], 'One more step explored ✦');
    expect(en['body'], contains('Welcome back to Earth'));
    AppLanguage.instance.configure('tr');
    await service.schedule(
      DateTime.now().add(const Duration(minutes: 5)),
      focus: false,
    );
    final tr =
        calls.lastWhere((c) => c.method == 'zonedSchedule').arguments as Map;
    expect(tr['title'], 'Yeni koordinatlar hazır');
    debugDefaultTargetPlatformOverride = null;
  });

  for (final compact in [false, true]) {
    testWidgets(
      'English screens fit including Atlas and settings, compact=$compact',
      (tester) async {
        tester.view.physicalSize = compact
            ? const Size(320, 568)
            : (const bool.fromEnvironment('STORE_ASSETS')
                  ? const Size(360, 640)
                  : const Size(390, 844));
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        if (compact) {
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        }
        for (final entry in {
          'SpaceGrotesk': 'assets/fonts/SpaceGrotesk.ttf',
          'SpaceMono': 'assets/fonts/SpaceMono-Regular.ttf',
          'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
        }.entries) {
          await (FontLoader(
            entry.key,
          )..addFont(rootBundle.load(entry.value))).load();
        }
        final state = FocusState(
          settings: FocusSettings(language: 'en', reduceMotion: true),
        );
        var now = DateTime(2026, 9, 9, 10);
        final c = FocusController(
          now: () => now,
          store: MemoryStore(state),
          notifications: FakeNotifications(),
          automaticTick: false,
        );
        await c.initialize();
        addTearDown(c.dispose);
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: AethelApp(controller: c),
          ),
        );
        await tester.pumpAndSettle();
        Future<void> capture(String name) async {
          expect(tester.takeException(), isNull);
          if (compact || !const bool.fromEnvironment('GENERATE_PREVIEWS')) {
            return;
          }
          await tester.runAsync(() async {
            final boundary =
                key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await boundary.toImage(
              pixelRatio: const bool.fromEnvironment('STORE_ASSETS') ? 3 : 2,
            );
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            await File('onizlemeler/$name.png')
                .writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }

        await capture('14-english-focus');
        await tester.tap(find.text('Atlas'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Earth'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await Scrollable.ensureVisible(
          tester.element(find.text('Earth')),
          alignment: 0.2,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Earth'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Imagine the journey'));
        await tester.pumpAndSettle();
        await capture('15-english-earth');
        await tester.ensureVisible(find.text('Close'));
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Journal'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('This week’s small steps'),
          250,
          scrollable: find.byType(Scrollable).last,
        );
        await capture('16-english-journal');
        await tester.tap(find.byTooltip('Timers and settings'));
        await tester.pumpAndSettle();
        expect(find.text('Language / Dil'), findsOneWidget);
        await capture('17-english-settings');
        Navigator.of(tester.element(find.text('Language / Dil'))).pop();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Focus'));
        await c.toggle();
        now = now.add(const Duration(minutes: 25));
        c.tick();
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        expect(find.text('Earth · Home'), findsOneWidget);
        await capture('18-english-break');
      },
    );
  }
}
