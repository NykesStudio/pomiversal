import '../l10n/language.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/catalog.dart';
import 'cosmic_scene.dart';
import 'theme.dart';

class DiscoveryArrival extends StatefulWidget {
  final KozmikCisim body;
  final Rect Function() destination;
  final VoidCallback onFinished;
  final Duration flightDuration;
  const DiscoveryArrival({
    super.key,
    required this.body,
    required this.destination,
    required this.onFinished,
    this.flightDuration = duration,
  });
  static const duration = Duration(milliseconds: 5600);
  @override
  State<DiscoveryArrival> createState() => _DiscoveryArrivalState();
}

class _DiscoveryArrivalState extends State<DiscoveryArrival>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flight =
      AnimationController(vsync: this, duration: widget.flightDuration)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) widget.onFinished();
        })
        ..forward();
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onFinished();
      });
      return SizedBox.shrink();
    }
    return Material(
      color: Colors.transparent,
      child: Semantics(
        liveRegion: true,
        label: l(
          '${widget.body.isim} yörüngesine giriş',
          'Arriving in orbit around ${widget.body.isim}',
        ),
        child: LayoutBuilder(
          builder: (context, box) => AnimatedBuilder(
            animation: _flight,
            builder: (context, _) {
              final t = _flight.value;
              final settle = Curves.easeInOutCubic.transform(
                ((t - .28) / .72).clamp(0, 1),
              );
              final textOpacity = (1.0 - ((t - .35) / .3).clamp(0, 1));
              return Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: Color(0xFF080D17)
                        .withValues(alpha: .97 * (1 - settle)),
                  ),
                  CustomPaint(
                    painter: _ArrivalPainter(
                      body: widget.body,
                      t: t,
                      target: widget.destination(),
                    ),
                  ),
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 58,
                    left: 24,
                    right: 24,
                    child: Opacity(
                      opacity: textOpacity,
                      child: Column(
                        children: [
                          Text(
                            l('YENİ KOORDİNATLAR', 'NEW DESTINATION'),
                            style: TextStyle(
                              color: muted,
                              fontSize: 12,
                              letterSpacing: 2,
                            ),
                          ),
                          SizedBox(height: 12),
                          Text(
                            widget.body.isim,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: ink,
                              fontSize: 32,
                              fontFamily: 'SpaceGrotesk',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: MediaQuery.paddingOf(context).bottom + 26,
                    right: 24,
                    child: FilledButton.tonalIcon(
                      key: Key('skip-arrival'),
                      onPressed: widget.onFinished,
                      icon: Icon(Icons.skip_next_rounded),
                      label: Text(l('Geçişi geç', 'Skip animation')),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _flight.dispose();
    super.dispose();
  }
}

class _ArrivalPainter extends CustomPainter {
  final KozmikCisim body;
  final double t;
  final Rect target;
  _ArrivalPainter({required this.body, required this.t, required this.target});
  @override
  void paint(Canvas canvas, Size size) {
    final settle = Curves.easeInOutCubic.transform(
      ((t - .28) / .72).clamp(0, 1),
    );
    final factor = body.boyutCarpani.clamp(.85, 1.2);
    final extent = body.tip == CisimTipi.gezegen ? .42 * factor : .76 * factor;
    final startSize = math.min(size.width, size.height) * .93 / extent;
    final units = startSize + (target.shortestSide - startSize) * settle;
    final center = Offset.lerp(
      Offset(size.width / 2, size.height * .47),
      target.center,
      settle,
    )!;
    final turn =
        Curves.easeInOutSine.transform((t / .90).clamp(0, 1)) * math.pi * 2;
    canvas.save();
    canvas.translate(center.dx - units / 2, center.dy - units / 2);
    CosmicPainter(
      body: body,
      progress: 0,
      phase: turn,
      resting: false,
      showOrbit: false,
    ).paint(canvas, Size.square(units));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ArrivalPainter old) =>
      old.t != t || old.target != target || old.body != body;
}
