import '../l10n/language.dart';

import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../domain/focus_state.dart';
import 'cosmic_scene.dart';
import 'theme.dart';

class JourneyMap extends StatelessWidget {
  final FocusState state;
  final ValueChanged<KozmikCisim> onDetails;
  const JourneyMap({super.key, required this.state, required this.onDetails});

  @override
  Widget build(BuildContext context) {
    final visited = state.history
        .where((r) => r.completed)
        .map((r) => r.destination)
        .toSet();
    return CustomScrollView(
      key: PageStorageKey('atlas-scroll'),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l('Keşif atlası', 'Exploration atlas'),
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                Text(
                  l(
                    '${state.unlocked} / 30 açık koordinat',
                    '${state.unlocked} / 30 destinations unlocked',
                  ),
                  style: TextStyle(color: warm),
                ),
                SizedBox(height: 10),
                Text(
                  l(
                    'Her 25 dakika toplam odak yeni bir koordinat açar. Kısa çalışmalar birleşir; molalarda eve dönersin.',
                    'Every 25 minutes of total focus unlocks a destination. Short sessions add up; breaks bring you home.',
                  ),
                  style: TextStyle(color: muted, height: 1.5),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 28),
          sliver: SliverList.builder(
            itemCount: katalog.length + 1,
            itemBuilder: (context, index) {
              final home = index == 0;
              final body = home ? dunya : katalog[index - 1];
              final unlocked = home || index <= state.unlocked;
              final target = !home && index == state.sessionDestination;
              final active = home
                  ? state.mode != SessionMode.focus
                  : target && state.mode == SessionMode.focus;
              final color = home ? Color(0xFF93BDED) : body.isikRengi;
              final caption = home
                  ? l(
                      'Ana üs · Her molada eve dönüş',
                      'Home base · Return here for every break',
                    )
                  : target
                  ? (state.mode == SessionMode.focus
                        ? l('Şimdiki rotan', 'Your current route')
                        : l(
                            'Dinlenme sonrası rotan',
                            'Your route after resting',
                          ))
                  : visited.contains(index)
                  ? l('Keşif günlüğüne işlendi', 'Recorded in your journal')
                  : unlocked
                  ? l('Keşfe açık', 'Ready to explore')
                  : l(
                      '${(state.focusMsUntil(index) / 60000).ceil()} dakika odak sonra açılır',
                      'Unlocks after ${(state.focusMsUntil(index) / 60000).ceil()} more min of focus',
                    );
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 760),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 30,
                          child: CustomPaint(
                            painter: _RouteLine(
                              color: unlocked ? color : line,
                              first: home,
                              last: index == katalog.length,
                              active: active,
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 14),
                            child: Material(
                              color: active
                                  ? Color.lerp(surface, color, .09)
                                  : surface.withValues(alpha: .72),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                                side: BorderSide(
                                  color: active
                                      ? color.withValues(alpha: .65)
                                      : line,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => onDetails(body),
                                child: Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      ExcludeSemantics(
                                        child: Opacity(
                                          opacity: unlocked ? 1 : .45,
                                          child: SizedBox.square(
                                            dimension: 78,
                                            child: CustomPaint(
                                              painter: CosmicPainter(
                                                body: body,
                                                progress: 0,
                                                phase: .3,
                                                resting: false,
                                                showOrbit: false,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              home
                                                  ? l('EVİMİZ', 'OUR HOME')
                                                  : l(
                                                      'KOORDİNAT ${index.toString().padLeft(2, '0')}',
                                                      'DESTINATION ${index.toString().padLeft(2, '0')}',
                                                    ),
                                              style: TextStyle(
                                                color: unlocked ? color : muted,
                                                fontSize: 10,
                                                letterSpacing: 1.4,
                                              ),
                                            ),
                                            SizedBox(height: 5),
                                            Text(
                                              body.isim,
                                              style: TextStyle(fontSize: 18),
                                            ),
                                            SizedBox(height: 5),
                                            Text(
                                              caption,
                                              style: TextStyle(
                                                color: muted,
                                                fontSize: 12,
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        unlocked
                                            ? Icons.chevron_right_rounded
                                            : Icons.lock_outline_rounded,
                                        size: 16,
                                        color: muted,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RouteLine extends CustomPainter {
  final Color color;
  final bool first, last, active;
  _RouteLine({
    required this.color,
    required this.first,
    required this.last,
    required this.active,
  });
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, 51);
    final paint = Paint()
      ..color = color.withValues(alpha: .5)
      ..strokeWidth = 1.3;
    if (!first) {
      canvas.drawLine(Offset(center.dx, 0), center - Offset(0, 9), paint);
    }
    if (!last) {
      for (double y = center.dy + 9; y < size.height; y += 8) {
        canvas.drawLine(
          Offset(center.dx, y),
          Offset(center.dx, (y + 4).clamp(0, size.height)),
          paint,
        );
      }
    }
    if (active) {
      canvas.drawCircle(
        center,
        13,
        Paint()..color = color.withValues(alpha: .14),
      );
    }
    canvas.drawCircle(center, active ? 6 : 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _RouteLine old) =>
      color != old.color ||
      first != old.first ||
      last != old.last ||
      active != old.active;
}
