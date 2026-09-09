import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Original vector artwork shared by launcher bitmaps and the store icon.
class SaturnIconPainter extends CustomPainter {
  const SaturnIconPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 108, size.height / 108);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 108, 108),
      Paint()..color = const Color(0xFF0A1425),
    );
    canvas.drawCircle(
      const Offset(54, 54),
      49,
      Paint()
        ..shader = ui.Gradient.radial(const Offset(54, 54), 49, [
          const Color(0xFF273040),
          const Color(0xFF0A1425),
        ]),
    );
    canvas.save();
    canvas.translate(54, 54);
    canvas.rotate(-.4);
    final ring = Rect.fromCenter(center: Offset.zero, width: 81, height: 27);
    canvas.drawOval(
      ring,
      Paint()
        ..color = const Color(0xFF8B7958)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.drawCircle(
      Offset.zero,
      23,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(-10, -10),
          49,
          [
            const Color(0xFFFFE4A5),
            const Color(0xFFD4AF67),
            const Color(0xFF5B4430),
          ],
          [0, .4, 1],
        ),
    );
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 23)),
    );
    for (final y in [-13.0, -5.0, 4.0, 13.0]) {
      final p = Path()
        ..moveTo(-25, y)
        ..quadraticBezierTo(0, y + 7, 25, y);
      canvas.drawPath(
        p,
        Paint()
          ..color = const Color(0x55766337)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    canvas.restore();
    canvas.drawArc(
      ring,
      0,
      3.141592653589793,
      false,
      Paint()
        ..color = const Color(0xFFF0D69B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset.zero, width: 87, height: 32),
      0,
      3.141592653589793,
      false,
      Paint()
        ..color = const Color(0xFFAD9060)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(SaturnIconPainter old) => false;
}
