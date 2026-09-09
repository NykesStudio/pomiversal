import '../l10n/language.dart';

import 'package:flutter/material.dart';

import '../domain/focus_state.dart';
import 'theme.dart';

class JourneyGoals extends StatelessWidget {
  final FocusState state;
  final DateTime now;
  const JourneyGoals({super.key, required this.state, required this.now});
  Widget _goal(String title, String detail, double progress, bool earned) =>
      Padding(
        padding: EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  earned ? Icons.verified_outlined : Icons.explore_outlined,
                  color: earned ? warm : muted,
                  size: 20,
                ),
                SizedBox(width: 8),
                Expanded(child: Text(title, style: TextStyle(fontSize: 15))),
              ],
            ),
            SizedBox(height: 6),
            Text(
              detail,
              style: TextStyle(color: muted, height: 1.4, fontSize: 12),
            ),
            SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress.clamp(0, 1),
              color: warm,
              backgroundColor: line,
              borderRadius: BorderRadius.circular(4),
              minHeight: 4,
            ),
          ],
        ),
      );
  @override
  Widget build(BuildContext context) {
    final week = dayKey(FocusState.weekStart(now));
    final days = state.weekActiveDays(now);
    final minutes = state.weekFocusMs(now) ~/ 60000;
    final badges = state.earnedBadges.toList()..sort((a, b) => b.compareTo(a));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l('Bu haftanın küçük adımları', 'This week’s small steps'),
                style: TextStyle(fontSize: 19),
              ),
              SizedBox(height: 6),
              Text(
                l(
                  'Pazartesi–Pazar · Kısa çalışmalar da birikir. Ara verdiğinde kazanımların silinmez.',
                  'Monday–Sunday · Short sessions add up. Taking time off never erases your progress.',
                ),
                style: TextStyle(color: muted, height: 1.5, fontSize: 12),
              ),
              _goal(
                l('Üç gün, üç dönüş', 'Three days, three returns'),
                l(
                  '$days / 3 gün · Bir günde en az 1 dakika odak yeterli.',
                  '$days / 3 days · At least 1 minute of focus counts toward a day.',
                ),
                days / 3,
                state.earnedBadges.contains('week:$week:days'),
              ),
              _goal(
                l('Kendine bir saat', 'An hour for yourself'),
                l(
                  '$minutes / 60 dakika · İstediğin kadar oturuma böl.',
                  '$minutes / 60 minutes · Split it into as many sessions as you like.',
                ),
                minutes / 60,
                state.earnedBadges.contains('week:$week:time'),
              ),
              if (badges.isNotEmpty) ...[
                SizedBox(height: 12),
                Material(
                  type: MaterialType.transparency,
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      l(
                        '${badges.length} kalıcı haftalık rozet',
                        'Weekly badges kept: ${badges.length}',
                      ),
                      style: TextStyle(fontSize: 14, color: warm),
                    ),
                    children: [
                      for (final badge in badges.take(20))
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.verified_outlined, color: warm),
                          title: Text(
                            badge.endsWith(':days')
                                ? l(
                                    'Üç gün, üç dönüş',
                                    'Three days, three returns',
                                  )
                                : l('Kendine bir saat', 'An hour for yourself'),
                          ),
                          subtitle: Text(
                            l(
                              '${badge.split(':')[1]} haftası',
                              'Week of ${badge.split(':')[1]}',
                            ),
                          ),
                        ),
                      if (badges.length > 20)
                        Text(
                          l(
                            'En son 20 rozet gösteriliyor; tüm kazanımlar kayıtlı.',
                            'Showing your latest 20 badges. All your badges are saved.',
                          ),
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: 14),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.unlocked == 30
                    ? l(
                        'Yeni Ufuklar · Keşif sonrası',
                        'New Horizons · Beyond the Atlas',
                      )
                    : l(
                        '30 koordinattan sonra: Yeni Ufuklar',
                        'After 30 destinations: New Horizons',
                      ),
                style: TextStyle(fontSize: 18),
              ),
              SizedBox(height: 8),
              Text(
                state.unlocked == 30
                    ? l(
                        'Haritan açık. Şimdi kendi ritminde yeni yolculuk notları kazan. Bu hedeflerin süresi dolmaz.',
                        'Your map is open. Earn new journey notes at your own pace. These goals never expire.',
                      )
                    : l(
                        'Harita tamamlandığında süre sınırı olmayan yeni hedefler ve yolculuk notları açılır.',
                        'Complete the map to unlock lasting goals and new journey notes.',
                      ),
                style: TextStyle(color: muted, height: 1.5, fontSize: 13),
              ),
              if (state.unlocked == 30)
                for (final goal in [
                  (
                    120,
                    l('Ufuk gözlemcisi', 'Horizon observer'),
                    l(
                      'Yeni bir ufuk için acele etmedin. Küçük adımlarını bir araya getirdin.',
                      'You reached a new horizon without rushing. Your small steps came together.',
                    ),
                  ),
                  (
                    300,
                    l('Yıldız haritacısı', 'Star cartographer'),
                    l(
                      'Yolculuğun artık bir çizgiden fazlası: kendine ayırdığın zamanın haritası.',
                      'Your journey is more than a line now: it is a map of the time you gave yourself.',
                    ),
                  ),
                  (
                    600,
                    l('Evrenin yol arkadaşı', 'Companion of the cosmos'),
                    l(
                      'Uzaklara giderken eve dönmeyi de öğrendin. Bu yolculuk kendi ritminde sürüyor.',
                      'As you travelled far, you also learned to come home. This journey continues at your own pace.',
                    ),
                  ),
                ])
                  _goal(
                    goal.$2,
                    state.deepSpaceMs >= goal.$1 * 60000
                        ? goal.$3
                        : l(
                            '${state.deepSpaceMs ~/ 60000} / ${goal.$1} dakika · 30. koordinatın açılmasından sonra',
                            '${state.deepSpaceMs ~/ 60000} / ${goal.$1} minutes · Since unlocking destination 30',
                          ),
                    state.deepSpaceMs / (goal.$1 * 60000),
                    state.deepSpaceMs >= goal.$1 * 60000,
                  ),
            ],
          ),
        ),
      ],
    );
  }
}
