import 'dart:ui' as ui;

import 'package:flutter/material.dart';

// Shared upper-left key light for all solid worlds.
void paintSphereLight(Canvas canvas, Offset center, double radius) {
  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..shader = ui.Gradient.radial(
        center + Offset(-radius * .4, -radius * .45),
        radius * 1.75,
        [
          const Color(0x38E9F3FF),
          Colors.transparent,
          const Color(0xA8000815),
          const Color(0xF5020610),
        ],
        [0, .30, .82, 1],
      ),
  );
}
