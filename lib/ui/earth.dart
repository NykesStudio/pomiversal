import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'sphere_light.dart';

// Hand-drawn, simplified longitude/latitude outlines. No third-party imagery.
const _continents = <List<Offset>>[
  [
    Offset(-168, 65),
    Offset(-155, 71),
    Offset(-133, 70),
    Offset(-127, 60),
    Offset(-110, 68),
    Offset(-92, 72),
    Offset(-78, 66),
    Offset(-63, 53),
    Offset(-55, 50),
    Offset(-65, 44),
    Offset(-79, 33),
    Offset(-81, 25),
    Offset(-87, 30),
    Offset(-97, 26),
    Offset(-88, 17),
    Offset(-83, 10),
    Offset(-78, 8),
    Offset(-87, 14),
    Offset(-96, 16),
    Offset(-106, 23),
    Offset(-113, 31),
    Offset(-123, 41),
    Offset(-128, 52),
    Offset(-142, 60),
    Offset(-156, 57),
  ],
  [
    Offset(-80, 9),
    Offset(-71, 12),
    Offset(-61, 9),
    Offset(-51, 3),
    Offset(-35, -6),
    Offset(-40, -20),
    Offset(-49, -29),
    Offset(-54, -39),
    Offset(-67, -55),
    Offset(-74, -49),
    Offset(-74, -30),
    Offset(-81, -5),
  ],
  [
    Offset(-54, 60),
    Offset(-44, 60),
    Offset(-21, 70),
    Offset(-23, 81),
    Offset(-45, 84),
    Offset(-62, 77),
  ],
  [
    Offset(-17, 21),
    Offset(-17, 14),
    Offset(-7, 5),
    Offset(7, 4),
    Offset(10, -2),
    Offset(13, -14),
    Offset(18, -35),
    Offset(28, -33),
    Offset(35, -23),
    Offset(41, -12),
    Offset(44, 2),
    Offset(51, 12),
    Offset(43, 11),
    Offset(34, 29),
    Offset(31, 31),
    Offset(23, 33),
    Offset(10, 37),
    Offset(-2, 35),
    Offset(-10, 30),
  ],
  [
    Offset(-10, 36),
    Offset(-9, 43),
    Offset(-2, 44),
    Offset(-5, 49),
    Offset(5, 52),
    Offset(10, 55),
    Offset(7, 60),
    Offset(18, 71),
    Offset(29, 71),
    Offset(30, 61),
    Offset(43, 67),
    Offset(63, 70),
    Offset(95, 77),
    Offset(118, 74),
    Offset(144, 71),
    Offset(179, 66),
    Offset(170, 60),
    Offset(154, 59),
    Offset(160, 51),
    Offset(143, 46),
    Offset(137, 36),
    Offset(129, 40),
    Offset(124, 33),
    Offset(121, 24),
    Offset(110, 19),
    Offset(107, 10),
    Offset(100, 5),
    Offset(98, 14),
    Offset(93, 21),
    Offset(89, 22),
    Offset(81, 7),
    Offset(74, 16),
    Offset(68, 25),
    Offset(59, 25),
    Offset(53, 16),
    Offset(44, 13),
    Offset(35, 29),
    Offset(36, 36),
    Offset(28, 41),
    Offset(24, 37),
    Offset(20, 40),
    Offset(16, 38),
    Offset(12, 44),
    Offset(6, 43),
    Offset(3, 40),
    Offset(0, 38),
  ],
  [
    Offset(113, -22),
    Offset(114, -34),
    Offset(130, -33),
    Offset(138, -38),
    Offset(149, -38),
    Offset(154, -28),
    Offset(146, -15),
    Offset(141, -11),
    Offset(136, -17),
    Offset(130, -12),
    Offset(120, -17),
  ],
  [Offset(47, -13), Offset(50, -16), Offset(47, -25), Offset(44, -23)],
  [Offset(-8, 50), Offset(-6, 58), Offset(-2, 59), Offset(1, 52)],
  [
    Offset(131, 33),
    Offset(136, 36),
    Offset(141, 42),
    Offset(145, 44),
    Offset(142, 36),
    Offset(135, 32),
  ],
  [Offset(95, 5), Offset(103, 0), Offset(106, -6), Offset(102, -5)],
  [Offset(108, 7), Offset(118, 7), Offset(118, -4), Offset(111, -4)],
  [Offset(130, -3), Offset(140, -3), Offset(151, -10), Offset(139, -9)],
  [
    Offset(166, -35),
    Offset(178, -39),
    Offset(168, -47),
    Offset(166, -44),
    Offset(174, -39),
  ],
];

// Clip each longitude copy at the visible hemisphere before projection.
List<Offset> _clipLongitude(List<Offset> input, double edge, bool lower) {
  final output = <Offset>[];
  if (input.isEmpty) return output;
  var previous = input.last;
  for (final point in input) {
    final inside = lower ? point.dx >= edge : point.dx <= edge;
    final previousInside = lower ? previous.dx >= edge : previous.dx <= edge;
    if (inside != previousInside) {
      final t = (edge - previous.dx) / (point.dx - previous.dx);
      output.add(Offset(edge, previous.dy + (point.dy - previous.dy) * t));
    }
    if (inside) output.add(point);
    previous = point;
  }
  return output;
}

void paintEarth(Canvas canvas, Offset c, double r, double phase) {
  canvas.drawCircle(
    c,
    r * 1.16,
    Paint()
      ..shader = ui.Gradient.radial(
        c,
        r * 1.16,
        [const Color(0x005CAFFF), const Color(0x445CAFFF), Colors.transparent],
        [.78, .86, 1],
      ),
  );
  canvas.save();
  canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
  canvas.drawCircle(c, r, Paint()..color = const Color(0xFF1F68A2));
  Offset project(double lon, double lat) {
    final a = lon * math.pi / 180 - phase;
    final b = lat * math.pi / 180;
    return c + Offset(math.sin(a) * math.cos(b), -math.sin(b)) * r;
  }

  final centerLongitude = (phase * 180 / math.pi) % 360;
  for (final continent in _continents) {
    for (final shift in [-360.0, 0.0, 360.0, 720.0]) {
      var points = continent
          .map((p) => Offset(p.dx + shift - centerLongitude, p.dy))
          .toList();
      points = _clipLongitude(_clipLongitude(points, -90, true), 90, false);
      if (points.length < 3) continue;
      final coast = Path();
      var first = true;
      for (var i = 0; i < points.length; i++) {
        final a = points[i], b = points[(i + 1) % points.length];
        final steps = (b - a).distance.ceil().clamp(1, 360);
        for (var j = 0; j < steps; j++) {
          final p = Offset.lerp(a, b, j / steps)!;
          final projected =
              c +
              Offset(
                    math.sin(p.dx * math.pi / 180) *
                        math.cos(p.dy * math.pi / 180),
                    -math.sin(p.dy * math.pi / 180),
                  ) *
                  r;
          if (first) {
            coast.moveTo(projected.dx, projected.dy);
            first = false;
          } else {
            coast.lineTo(projected.dx, projected.dy);
          }
        }
      }
      coast.close();
      canvas.drawPath(
        coast,
        Paint()
          ..shader = ui.Gradient.linear(
            c - Offset(0, r),
            c + Offset(0, r),
            [
              const Color(0xFFCBD7C5),
              const Color(0xFF7EAB8A),
              const Color(0xFFD2BC83),
              const Color(0xFF548B71),
              const Color(0xFF88A78A),
            ],
            [0, .25, .34, .52, 1],
          ),
      );
      canvas.drawPath(
        coast,
        Paint()
          ..color = const Color(0x336DE3D6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .007,
      );
    }
  }
  // Polar ice and curved cloud fronts travel with the globe.
  canvas.drawOval(
    Rect.fromCenter(
      center: c - Offset(0, r * .98),
      width: r * .72,
      height: r * .10,
    ),
    Paint()..color = const Color(0xFFF0F6F8),
  );
  canvas.drawOval(
    Rect.fromCenter(
      center: c + Offset(0, r * .98),
      width: r * .95,
      height: r * .12,
    ),
    Paint()..color = const Color(0xFFEAF2F5),
  );
  final random = math.Random(7331);
  for (var i = 0; i < 48; i++) {
    final lon = random.nextDouble() * 360 - 180;
    final lat = random.nextDouble() * 126 - 63;
    final cloud = Path();
    var drawing = false;
    for (var k = 0; k < 15; k++) {
      final lng = lon + k * 1.4;
      if (math.cos(lng * math.pi / 180 - phase) < .05) {
        drawing = false;
        continue;
      }
      final p = project(lng, lat + math.sin(k * .27 + i) * 2.5);
      if (!drawing) {
        cloud.moveTo(p.dx, p.dy);
        drawing = true;
      } else {
        cloud.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      cloud,
      Paint()
        ..color = Colors.white.withValues(alpha: .09)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .055
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .012),
    );
    canvas.drawPath(
      cloud,
      Paint()
        ..color = Colors.white.withValues(alpha: .18 + random.nextDouble() * .4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * (.009 + random.nextDouble() * .023)
        ..strokeCap = StrokeCap.round,
    );
  }
  paintSphereLight(canvas, c, r);
  canvas.restore();
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..color = const Color(0x885BA9DE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1,
  );
}
