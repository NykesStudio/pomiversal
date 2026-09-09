import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/ui/saturn_icon.dart';

void main() {
  test('Generate Saturn launcher icons from original vector artwork', () async {
    for (final entry in {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
      'store': 512,
    }.entries) {
      final recorder = ui.PictureRecorder();
      const SaturnIconPainter().paint(
        ui.Canvas(recorder),
        ui.Size.square(entry.value.toDouble()),
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(entry.value, entry.value);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      expect(bytes, isNotNull);
      if (const bool.fromEnvironment('GENERATE_ICONS')) {
        final file = File(
          entry.key == 'store'
              ? 'onizlemeler/06-saturn-simge.png'
              : 'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
        );
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes!.buffer.asUint8List());
      }
      image.dispose();
      picture.dispose();
    }
  });
}
