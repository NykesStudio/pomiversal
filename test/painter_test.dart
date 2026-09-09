import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:kozmik_pomodoro/data/catalog.dart';
import 'package:kozmik_pomodoro/ui/cosmic_scene.dart';

void main() {
  test('Every destination and break paints at small and large sizes', () async {
    for (final body in [...katalog, dunya]) {
      for (final size in [96.0, 190.0, 330.0]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        CosmicPainter(
          body: body,
          progress: .7,
          phase: 1.2,
          resting: false,
        ).paint(canvas, ui.Size.square(size));
        CosmicPainter(
          body: body,
          progress: .3,
          phase: 0,
          resting: true,
        ).paint(canvas, ui.Size.square(size));
        final picture = recorder.endRecording();
        final image = await picture.toImage(size.toInt(), size.toInt());
        expect(image.width, size.toInt());
        image.dispose();
        picture.dispose();
      }
    }
  });
}
