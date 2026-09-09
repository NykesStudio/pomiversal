import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/data/catalog.dart';
import 'package:kozmik_pomodoro/ui/cosmic_scene.dart';
import 'package:kozmik_pomodoro/ui/privacy_panel.dart';
import 'package:kozmik_pomodoro/ui/theme.dart';
import 'package:kozmik_pomodoro/l10n/language.dart';

void main() {
  testWidgets('Privacy policy is accessible in both languages', (tester) async {
    for (final lang in ['tr', 'en']) {
      AppLanguage.instance.configure(lang);
      await tester.pumpWidget(
        MaterialApp(
          theme: aethelTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showPrivacy(context),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        find.text('NykesStudio · POMİVERSAL\nsenpaishouko@gmail.com'),
        findsOneWidget,
      );
      expect(
        find.text(
          lang == 'tr' ? 'Geliştirici ve kapsam' : 'Developer and scope',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
    AppLanguage.instance.configure('tr');
  });
  test('Render original store feature graphics', () async {
    if (!const bool.fromEnvironment('STORE_ASSETS')) return;
    await (FontLoader(
      'SpaceGrotesk',
    )..addFont(rootBundle.load('assets/fonts/SpaceGrotesk.ttf'))).load();
    for (final lang in ['tr', 'en']) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 1024, 500),
        Paint()..color = const Color(0xFF0B101A),
      );
      for (var i = 0; i < 95; i++) {
        canvas.drawCircle(
          Offset((i * 137 % 1024).toDouble(), (i * 71 % 500).toDouble()),
          i % 4 == 0 ? 1.3 : .6,
          Paint()..color = const Color(0xFF586C88),
        );
      }
      canvas.save();
      canvas.translate(605, 55);
      CosmicPainter(
        body: katalog[2],
        progress: 0,
        phase: .3,
        resting: false,
        showOrbit: false,
      ).paint(canvas, const Size(380, 380));
      canvas.restore();
      void text(String value, double y, double size, Color color) {
        final painter = TextPainter(
          text: TextSpan(
            text: value,
            style: TextStyle(
              fontFamily: 'SpaceGrotesk',
              fontSize: size,
              color: color,
              height: 1.3,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: 540);
        painter.paint(canvas, Offset(64, y));
      }

      text('POMİVERSAL', 100, 42, const Color(0xFFF2F0EA));
      text(
        lang == 'tr'
            ? 'Odaklan. Keşfet.\nDünya’ya dön.'
            : 'Focus. Explore.\nReturn to Earth.',
        180,
        37,
        const Color(0xFFEBA57A),
      );
      text(
        lang == 'tr'
            ? 'Kendi ritminde bir uzay yolculuğu'
            : 'A space journey at your own pace',
        320,
        20,
        const Color(0xFFA5AFBF),
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(1024, 500);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final f = File('../Play-Store-hazirlik/feature-$lang.png');
      await f.writeAsBytes(data!.buffer.asUint8List());
      image.dispose();
      picture.dispose();
    }
  });
}
