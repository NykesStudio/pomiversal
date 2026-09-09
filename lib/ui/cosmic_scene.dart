import '../l10n/language.dart';

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/catalog.dart';
import 'earth.dart';
import 'sphere_light.dart';

class CosmicScene extends StatefulWidget {
  final KozmikCisim body;
  final double progress;
  final bool focusing;
  final bool resting;
  final bool reduceMotion;
  final double size;
  final VoidCallback? onDetails;
  const CosmicScene({
    super.key,
    required this.body,
    this.progress = 0,
    this.focusing = false,
    this.resting = false,
    this.reduceMotion = false,
    this.size = 300,
    this.onDetails,
  });

  @override
  State<CosmicScene> createState() => _CosmicSceneState();
}

class _CosmicSceneState extends State<CosmicScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 120),
  );
  double _drag = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _configure();
  }

  @override
  void didUpdateWidget(CosmicScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    _configure();
  }

  void _configure() {
    final quiet =
        widget.reduceMotion ||
        widget.focusing ||
        MediaQuery.disableAnimationsOf(context);
    if (quiet) {
      _animation.stop();
    } else if (!_animation.isAnimating) {
      _animation.repeat();
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.resting
        ? l(
            'Dünya görseli · Dinlenmek için evdesin',
            'Earth illustration · You are home to rest',
          )
        : l(
            '${widget.body.isim} görseli',
            'Illustration of ${widget.body.isim}',
          ),
    button: widget.onDetails != null,
    onTap: widget.onDetails,
    child: GestureDetector(
      excludeFromSemantics: true,
      onTap: widget.onDetails,
      onPanUpdate: widget.focusing || widget.resting
          ? null
          : (d) => setState(() => _drag += d.delta.dx * 0.008),
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (_, _) => CustomPaint(
              painter: CosmicPainter(
                body: widget.body,
                progress: widget.progress,
                phase: _animation.value * math.pi * 2 + _drag,
                resting: widget.resting,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }
}

class CosmicPainter extends CustomPainter {
  final KozmikCisim body;
  final double progress;
  final double phase;
  final bool resting;
  final bool showOrbit;
  const CosmicPainter({
    required this.body,
    required this.progress,
    required this.phase,
    required this.resting,
    this.showOrbit = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final unit = math.min(size.width, size.height);
    final center = Offset(size.width / 2, size.height / 2);
    final orbit = unit * .455;
    final accent = resting ? const Color(0xFF93BDED) : body.isikRengi;
    if (showOrbit) {
      canvas.drawCircle(
        center,
        orbit,
        Paint()
          ..color = accent.withValues(alpha: .10)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      for (var i = 0; i < 60; i++) {
        final angle = i * math.pi / 30;
        final offset = Offset(math.cos(angle), math.sin(angle));
        canvas.drawLine(
          center + offset * (orbit - (i % 5 == 0 ? 6 : 3)),
          center + offset * orbit,
          Paint()
            ..color = const Color(0xFF394451)
            ..strokeWidth = 1,
        );
      }
      if (progress > 0) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: orbit),
          -math.pi / 2,
          progress * math.pi * 2,
          false,
          Paint()
            ..color = accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round,
        );
        final end =
            center +
            Offset(
                  math.sin(progress * math.pi * 2),
                  -math.cos(progress * math.pi * 2),
                ) *
                orbit;
        canvas.drawCircle(end, 4, Paint()..color = accent);
        canvas.drawCircle(
          end,
          8,
          Paint()..color = accent.withValues(alpha: .18),
        );
      }
    }
    final r = unit * .21 * body.boyutCarpani.clamp(.85, 1.2);
    if (resting) {
      paintEarth(canvas, center, unit * .26, phase);
    } else {
      switch (body.tip) {
        case CisimTipi.gezegen:
        case CisimTipi.halkaliGezegen:
          _planet(canvas, center, r);
        case CisimTipi.karaDelik:
          _blackHole(canvas, center, r * .72);
        case CisimTipi.ikiliKaraDelik:
          final shift = Offset(
            math.cos(phase) * r * .75,
            math.sin(phase) * r * .35,
          );
          _blackHole(canvas, center - shift, r * .57);
          _blackHole(canvas, center + shift, r * .30);
        case CisimTipi.kuasar:
          _jet(canvas, center, r);
          _blackHole(canvas, center, r * .65);
      }
    }
  }

  void _planet(Canvas canvas, Offset c, double r) {
    if (body.kodAd == 'SOL-III') {
      paintEarth(canvas, c, r, phase);
      return;
    }
    final color = body.isikRengi;
    canvas.drawCircle(
      c,
      r * 1.5,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          r * 1.5,
          [
            color.withValues(alpha: .0),
            color.withValues(alpha: .10),
            Colors.transparent,
          ],
          [.5, .68, 1],
        ),
    );
    if (body.tip == CisimTipi.halkaliGezegen) {
      _rings(canvas, c, r, front: false);
    }
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    canvas.drawCircle(c, r, Paint()..color = color);
    final random = math.Random(body.seviyeNo * 819);
    final bands = [3, 4, 6, 9, 11, 13, 16, 18, 24].contains(body.seviyeNo);
    if (bands) {
      for (int i = 0; i < 52; i++) {
        final y = c.dy - r + i * r * 2 / 52;
        final path = Path()..moveTo(c.dx - r, y);
        for (int k = 0; k <= 40; k++) {
          final x = c.dx - r + k * r / 20;
          path.lineTo(
            x,
            y +
                (math.sin(k * .24 + i + phase) +
                        .4 * math.sin(k * .61 - phase + i * .7)) *
                    r *
                    .019,
          );
        }
        canvas.drawPath(
          path,
          Paint()
            ..color = (i.isEven ? Colors.white : body.golgeRengi).withValues(
              alpha: .1 + random.nextDouble() * .28,
            )
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * (.014 + random.nextDouble() * .04),
        );
      }
      if (body.seviyeNo == 6) {
        canvas.drawOval(
          Rect.fromCenter(
            center: c + Offset(-r * .25, r * .28),
            width: r * .55,
            height: r * .22,
          ),
          Paint()..color = const Color(0xFFA34F36),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: c + Offset(-r * .27, r * .28),
            width: r * .36,
            height: r * .11,
          ),
          Paint()..color = const Color(0xFFDFA77F),
        );
      }
    } else {
      final grain = math.Random(body.seviyeNo * 731);
      for (var i = 0; i < 420; i++) {
        final lon = grain.nextDouble() * math.pi * 2 + phase;
        final lat = math.asin(grain.nextDouble() * 2 - 1);
        final size = r * (.003 + grain.nextDouble() * .012);
        final bright = grain.nextBool();
        if (math.cos(lon) <= 0) continue;
        final p = c + Offset(math.sin(lon) * math.cos(lat), math.sin(lat)) * r;
        canvas.drawOval(
          Rect.fromCenter(center: p, width: size * math.cos(lon), height: size),
          Paint()
            ..color = (bright ? Colors.white : body.golgeRengi).withValues(
              alpha: .19,
            ),
        );
      }
      // Seeded surface marks stay attached to the sphere; horizontal pan changes longitude.
      for (var i = 0; i < 170; i++) {
        final longitude = random.nextDouble() * math.pi * 2 + phase;
        final latitude = math.asin(random.nextDouble() * 2 - 1);
        final radius = r * (.008 + random.nextDouble() * .065);
        final opacity = .12 + random.nextDouble() * .23;
        final visibility = math.cos(longitude);
        if (visibility < 0) continue;
        final p =
            c +
            Offset(
              math.sin(longitude) * math.cos(latitude) * r,
              math.sin(latitude) * r,
            );

        final rect = Rect.fromCenter(
          center: p,
          width: radius * 2 * visibility,
          height: radius * 1.5,
        );
        canvas.drawOval(
          rect,
          Paint()..color = body.golgeRengi.withValues(alpha: opacity),
        );
        canvas.drawArc(
          rect,
          math.pi * .9,
          math.pi,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: .12)
            ..style = PaintingStyle.stroke
            ..strokeWidth = .7,
        );
      }
      if (body.seviyeNo == 26) {
        final ice = math.Random(body.seviyeNo * 991);
        for (var i = 0; i < 42; i++) {
          final longitude = ice.nextDouble() * math.pi * 2 + phase;
          final latitude = math.asin(ice.nextDouble() * 2 - 1);
          final scale = r * (.035 + ice.nextDouble() * .13);
          final visible = math.cos(longitude);
          if (visible < 0) continue;
          final p =
              c +
              Offset(
                    math.sin(longitude) * math.cos(latitude),
                    math.sin(latitude),
                  ) *
                  r;
          final facet = Path()
            ..moveTo(p.dx - scale * visible, p.dy)
            ..lineTo(p.dx, p.dy - scale * .5)
            ..lineTo(p.dx + scale * visible, p.dy + scale * .2)
            ..lineTo(p.dx, p.dy + scale)
            ..close();
          canvas.drawPath(facet, Paint()..color = const Color(0x22E1FAFF));
          canvas.drawPath(
            facet,
            Paint()
              ..color = const Color(0x3357A6C1)
              ..style = PaintingStyle.stroke
              ..strokeWidth = r * .005,
          );
        }
        for (var i = 0; i < 20; i++) {
          var p =
              c +
              Offset(
                (random.nextDouble() * 2 - 1) * r,
                (random.nextDouble() * 2 - 1) * r,
              );
          final crack = Path()..moveTo(p.dx, p.dy);
          for (var j = 0; j < 6; j++) {
            p += Offset((random.nextDouble() - .5) * r * .4, r * .13);
            crack.lineTo(p.dx, p.dy);
          }
          canvas.drawPath(
            crack,
            Paint()
              ..color = const Color(0xFF776A64).withValues(alpha: .55)
              ..style = PaintingStyle.stroke
              ..strokeWidth = .8,
          );
        }
      }
    }
    paintSphereLight(canvas, c, r);
    canvas.restore();
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = color.withValues(alpha: .20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    if (body.tip == CisimTipi.halkaliGezegen) _rings(canvas, c, r, front: true);
  }

  void _rings(Canvas canvas, Offset c, double r, {required bool front}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-.35 + math.sin(phase) * .10);
    for (int i = 0; i < 18; i++) {
      if (i == 10 || i == 11) continue;
      final radius = r * (1.2 + i * .028);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: radius * 2,
        height: radius * .57,
      );
      canvas.drawArc(
        rect,
        front ? 0 : math.pi,
        math.pi,
        false,
        Paint()
          ..color = body.isikRengi.withValues(
            alpha: front ? .45 + (i % 3) * .12 : .2,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .021,
      );
    }
    canvas.restore();
  }

  void _blackHole(Canvas canvas, Offset c, double r) {
    final color = body.isikRengi;
    canvas.drawCircle(
      c,
      r * 2.0,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          r * 2,
          [
            color.withValues(alpha: .4),
            color.withValues(alpha: .12),
            Colors.transparent,
          ],
          [.4, .6, 1],
        ),
    );
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-.18);
    for (var i = 0; i < 24; i++) {
      final radius = r * (1.08 + i * .032);
      final oval = Rect.fromCenter(
        center: Offset.zero,
        width: radius * 2.1,
        height: radius * .52,
      );
      canvas.drawOval(
        oval,
        Paint()
          ..color = Color.lerp(
            Colors.white,
            color,
            i / 24,
          )!.withValues(alpha: .8 - i * .025)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .03,
      );
    }
    canvas.drawCircle(Offset.zero, r, Paint()..color = const Color(0xFF010309));
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r * 1.02),
      math.pi * .95,
      math.pi * 1.1,
      false,
      Paint()
        ..shader = ui.Gradient.sweep(
          Offset.zero,
          [color, const Color(0xFFFFF5E6), color],
          [0, .5, 1],
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .045,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset.zero, width: r * 3.2, height: r * .6),
      0,
      math.pi,
      false,
      Paint()
        ..color = color.withValues(alpha: .85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .05,
    );
    canvas.restore();
  }

  void _jet(Canvas canvas, Offset c, double r) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(.22);
    for (final sign in [-1.0, 1.0]) {
      final path = Path()
        ..moveTo(-r * .1, 0)
        ..lineTo(-r * .03, sign * r * 1.8)
        ..lineTo(r * .03, sign * r * 1.8)
        ..lineTo(r * .1, 0)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(0, sign * r * 1.8),
            [
              Colors.white,
              body.isikRengi.withValues(alpha: .6),
              Colors.transparent,
            ],
            [0, .4, 1],
          ),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CosmicPainter old) =>
      old.body != body ||
      old.progress != progress ||
      old.phase != phase ||
      old.resting != resting ||
      old.showOrbit != showOrbit;
}

class StarField extends StatelessWidget {
  final Color accent;
  const StarField({super.key, required this.accent});
  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: CustomPaint(painter: _StarPainter(accent)));
}

class _StarPainter extends CustomPainter {
  final Color accent;
  _StarPainter(this.accent);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .5, size.height * .36);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF080D17),
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          math.max(size.width, size.height) * .7,
          [accent.withValues(alpha: .085), Colors.transparent],
        ),
    );
    final random = math.Random(1984);
    for (var i = 0; i < 85; i++) {
      final point = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      canvas.drawCircle(
        point,
        .3 + random.nextDouble() * .65,
        Paint()
          ..color = const Color(0xFFDDE7F4)
              .withValues(alpha: .12 + random.nextDouble() * .32),
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.accent != accent;
}
