import 'privacy_panel.dart';
import '../l10n/language.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../domain/focus_state.dart';
import '../services/focus_controller.dart';
import 'cosmic_scene.dart';
import 'theme.dart';
import 'journey_goals.dart';
import 'journey_map.dart';
import '../data/journey_summary.dart';

class AtlasPanel extends StatelessWidget {
  final FocusController controller;
  const AtlasPanel({super.key, required this.controller});
  @override
  Widget build(BuildContext context) => JourneyMap(
    state: controller.state,
    onDetails: (body) =>
        showBodyDetails(context, body, controller.state.unlocked),
  );
}

Future<void> showBodyDetails(
  BuildContext context,
  KozmikCisim body,
  int unlocked,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: .78,
    minChildSize: .4,
    maxChildSize: .95,
    builder: (context, scroll) => SingleChildScrollView(
      controller: scroll,
      padding: EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: CosmicScene(
              body: body,
              size: body.seviyeNo == 0 ? 280 : 210,
              reduceMotion: true,
            ),
          ),
          Text(
            body.isim,
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 6),
          Text(
            '${body.kodAd} · ${body.tur}',
            style: TextStyle(color: body.isikRengi, fontSize: 14),
          ),
          SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(body.olcek)),
              Chip(
                label: Text(
                  body.seviyeNo == 0
                      ? l('Ana üs', 'Home base')
                      : body.seviyeNo <= unlocked
                      ? l('Keşfe açık', 'Ready to explore')
                      : l(
                          'Henüz açılmadı · Süreyi Atlas’ta gör',
                          'Locked · See the time needed in the Atlas',
                        ),
                ),
              ),
              Chip(label: Text(body.bilgiDurumu)),
            ],
          ),
          SizedBox(height: 16),
          Text(
            body.bilgiDurumu == l('Kurgu', 'Fiction')
                ? l('Kurgu notu', 'Fiction note')
                : l('Bilgi notu', 'Science note'),
            style: TextStyle(fontSize: 13, color: muted),
          ),
          SizedBox(height: 8),
          Text(
            body.aciklama,
            style: TextStyle(fontSize: 16, height: 1.75, color: ink),
          ),
          SizedBox(height: 20),
          Text(
            l('Yolculuk hayali', 'Imagine the journey'),
            style: TextStyle(fontSize: 13, color: warm),
          ),
          SizedBox(height: 8),
          Text(body.yolculukNotu, style: TextStyle(fontSize: 15, height: 1.6)),
          SizedBox(height: 20),
          Text(
            l(
              'Görseller sanatsal temsildir; ölçekli bilimsel model değildir.',
              'These are artistic illustrations, not scientific models to scale.',
            ),
            style: TextStyle(fontSize: 12, height: 1.5, color: muted),
          ),
          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l('Kapat', 'Close')),
            ),
          ),
        ],
      ),
    ),
  ),
);

class JournalPanel extends StatelessWidget {
  final FocusController controller;
  const JournalPanel({super.key, required this.controller});
  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    return ListView.builder(
      key: PageStorageKey('journal-scroll'),
      padding: EdgeInsets.fromLTRB(24, 20, 24, 28),
      itemCount: s.history.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l('Yolculuk günlüğü', 'Journey journal'),
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l('DÜNYA’DAN NOTLAR', 'NOTES FROM EARTH'),
                      style: TextStyle(
                        color: warm,
                        fontSize: 11,
                        letterSpacing: 1.6,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      journeySummary(s, controller.now()),
                      style: TextStyle(fontSize: 18, height: 1.5),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _stat(
                    l('TOPLAM ODAK', 'TOTAL FOCUS'),
                    durationLabel(s.totalMs),
                  ),
                  _stat(
                    l('TAMAMLANAN', 'COMPLETED'),
                    l(
                      '${s.completedFocus} oturum',
                      'Sessions: ${s.completedFocus}',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              _WeekChart(state: s, now: controller.now()),
              SizedBox(height: 18),
              JourneyGoals(state: s, now: controller.now()),
              SizedBox(height: 28),
              Text(
                l('Son oturumlar', 'Recent sessions'),
                style: TextStyle(fontSize: 20),
              ),
              SizedBox(height: 8),
              Text(
                l(
                  'Tamamlanan ve kısmi çalışmalar burada görünür.',
                  'Your completed and partial sessions appear here.',
                ),
                style: TextStyle(color: muted, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 18),
              if (s.history.isEmpty)
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.nights_stay_outlined, color: warm),
                      SizedBox(height: 12),
                      Text(
                        l(
                          'İlk yolculuğun seni bekliyor.',
                          'Your first journey awaits.',
                        ),
                        style: TextStyle(fontSize: 17),
                      ),
                      SizedBox(height: 8),
                      Text(
                        l(
                          'Bir odak oturumu tamamladığında keşiflerin burada birikmeye başlayacak.',
                          'Complete a focus session to start your exploration journal.',
                        ),
                        style: TextStyle(color: muted, height: 1.6),
                      ),
                    ],
                  ),
                ),
              if (s.history.length >= 1000)
                Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    l(
                      'Son 1.000 oturum gösteriliyor. Toplamlar tüm çalışmalarını kapsar.',
                      'Showing your latest 1,000 sessions. Totals include all your work.',
                    ),
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ),
            ],
          );
        }
        final record = s.history[index - 1];
        final body = katalog[record.destination - 1];
        final d = record.endedAt;
        return Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Panel(
            padding: EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  record.completed
                      ? Icons.check_circle_outline
                      : Icons.pause_circle_outline,
                  color: record.completed ? body.isikRengi : muted,
                  size: 22,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(body.isim, style: TextStyle(fontSize: 15)),
                      SizedBox(height: 5),
                      Text(
                        '${d.day}.${d.month}.${d.year} · ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      SizedBox(height: 3),
                      Text(
                        record.completed
                            ? l(
                                'Tamamlandı · Emeğin kaydedildi',
                                'Completed · Your effort is saved',
                              )
                            : l(
                                'Kısmi çalışma · Süren korundu',
                                'Partial session · Your time is saved',
                              ),
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  durationLabel(record.focusMs),
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _stat(String label, String value) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.1),
        ),
        SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 23)),
      ],
    ),
  );
}

class _WeekChart extends StatelessWidget {
  final FocusState state;
  final DateTime now;
  const _WeekChart({required this.state, required this.now});
  @override
  Widget build(BuildContext context) {
    final days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day - 6 + i),
    );
    final values = days.map((d) => state.dailyMs[dayKey(d)] ?? 0).toList();
    final maxValue = math.max(60000, values.reduce(math.max));
    final names = [
      l('Pt', 'Mo'),
      l('Sa', 'Tu'),
      l('Ça', 'We'),
      l('Pe', 'Th'),
      l('Cu', 'Fr'),
      l('Ct', 'Sa'),
      l('Pa', 'Su'),
    ];
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l('Son 7 gün', 'Last 7 days'), style: TextStyle(fontSize: 16)),
          SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(
              7,
              (i) => Expanded(
                child: Semantics(
                  label:
                      '${days[i].day}.${days[i].month}: ${durationLabel(values[i])}',
                  child: Tooltip(
                    message: durationLabel(values[i]),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 90,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: 19,
                              height: math.max(3, values[i] / maxValue * 90),
                              decoration: BoxDecoration(
                                color: i == 6 ? warm : Color(0xFF4B5C74),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          names[days[i].weekday - 1],
                          style: TextStyle(
                            color: i == 6 ? ink : muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            l(
              'Bugün ${durationLabel(state.todayMs(now))} · ${state.todaySessions(now)} tamamlanan oturum',
              'Today: ${durationLabel(state.todayMs(now))} · Completed sessions: ${state.todaySessions(now)}',
            ),
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

Future<void> showSettings(BuildContext context, FocusController controller) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _SettingsPanel(controller: controller),
    );

class _SettingsPanel extends StatefulWidget {
  final FocusController controller;
  const _SettingsPanel({required this.controller});
  @override
  State<_SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends State<_SettingsPanel> {
  late final FocusSettings draft = FocusSettings.fromJson(
    widget.controller.state.settings.toJson(),
  );
  bool saving = false;
  @override
  Widget build(BuildContext context) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: .85,
    minChildSize: .45,
    maxChildSize: .96,
    builder: (context, scroll) => SingleChildScrollView(
      controller: scroll,
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l('Kendi ritmini bul', 'Find your rhythm'),
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 8),
          Text(
            l(
              'Süre değişiklikleri başlamış oturumu etkilemez. Bir sonraki oturumda uygulanır.',
              'Timer changes apply to your next session. Your current session keeps its duration.',
            ),
            style: TextStyle(color: muted, height: 1.6, fontSize: 14),
          ),
          SizedBox(height: 20),
          Text(
            l('Dil / Language', 'Language / Dil'),
            style: TextStyle(fontSize: 18),
          ),
          SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in [
                ('system', l('Telefon dili', 'System language')),
                ('tr', 'Türkçe'),
                ('en', 'English'),
              ])
                ChoiceChip(
                  key: ValueKey('language-${option.$1}'),
                  label: Text(option.$2),
                  selected: draft.language == option.$1,
                  onSelected: saving
                      ? null
                      : (_) => setState(() => draft.language = option.$1),
                ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            l(
              'Dil tercihin ayarları kaydettiğinde uygulanır.',
              'Your language choice takes effect when you save settings.',
            ),
            style: TextStyle(color: muted, fontSize: 13),
          ),
          SizedBox(height: 20),
          _slider(
            l('Odak süresi', 'Focus duration'),
            draft.focusMinutes,
            1,
            120,
            (n) => draft.focusMinutes = n,
          ),
          _slider(
            l('Kısa mola', 'Short break'),
            draft.shortMinutes,
            1,
            30,
            (n) => draft.shortMinutes = n,
          ),
          _slider(
            l('Uzun mola', 'Long break'),
            draft.longMinutes,
            5,
            60,
            (n) => draft.longMinutes = n,
          ),
          _slider(
            l('Uzun mola aralığı', 'Long break interval'),
            draft.longEvery,
            2,
            8,
            (n) => draft.longEvery = n,
            unit: l('oturum', 'sessions'),
          ),
          _slider(
            l('Günlük hedef', 'Daily goal'),
            draft.dailyGoal,
            1,
            12,
            (n) => draft.dailyGoal = n,
            unit: l('oturum', 'sessions'),
          ),
          Divider(height: 32),
          Text(
            l('Keşfe varış', 'Arrival animation'),
            style: TextStyle(fontSize: 18),
          ),
          SizedBox(height: 6),
          Text(
            l(
              'Yeni koordinatlarda gösterinin süresini seç.',
              'Choose the animation length for new destinations.',
            ),
            style: TextStyle(color: muted, fontSize: 13),
          ),
          SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in [
                (0, l('Kapalı', 'Off')),
                (1, l('Kısa · 1,8 sn', 'Short · 1.8 sec')),
                (2, l('Sinematik · 5,6 sn', 'Cinematic · 5.6 sec')),
              ])
                ChoiceChip(
                  label: Text(option.$2),
                  selected: draft.arrivalStyle == option.$1,
                  onSelected: saving
                      ? null
                      : (_) => setState(() => draft.arrivalStyle = option.$1),
                ),
            ],
          ),
          SizedBox(height: 12),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              l('Hareketi azalt', 'Reduce motion'),
              style: TextStyle(fontSize: 16),
            ),
            subtitle: Text(
              l(
                'Gök cismi animasyonlarını durdurur. Odak sırasında hareket zaten durur.',
                'Pause celestial animations. Motion already pauses while you focus.',
              ),
              style: TextStyle(color: muted, fontSize: 13),
            ),
            value: draft.reduceMotion,
            onChanged: saving
                ? null
                : (v) => setState(() => draft.reduceMotion = v),
          ),
          SizedBox(height: 8),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              l('Oturum bitiş bildirimi', 'Session completion alerts'),
              style: TextStyle(fontSize: 16),
            ),
            subtitle: Text(
              widget.controller.notifications.supported
                  ? l(
                      'Uygulama arka plandayken haber verir. Kesin alarm izni yoksa Android bildirimi geciktirebilir.',
                      'Get an alert while the app is in the background. Without exact alarm permission, Android may delay it.',
                    )
                  : l(
                      'Bildirimler Android uygulamasında kullanılabilir.',
                      'Notifications are available in the Android app.',
                    ),
              style: TextStyle(color: muted, fontSize: 13),
            ),
            value: draft.notifications,
            onChanged: saving || !widget.controller.notifications.supported
                ? null
                : (v) => setState(() => draft.notifications = v),
          ),
          SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setState(() => saving = true);
                      final granted = await widget.controller.updateSettings(
                        draft,
                      );
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            widget.controller.error != null
                                ? l(
                                    'Ayarlar uygulandı ancak kayıt veya bildirim doğrulanamadı. Ana ekrandaki uyarıyı kontrol et.',
                                    'Settings were applied, but saving or notifications could not be confirmed. Check the warning on the home screen.',
                                  )
                                : granted
                                ? l(
                                    'Ritmin kaydedildi.',
                                    'Your rhythm is saved.',
                                  )
                                : l(
                                    'Süreler kaydedildi. Bildirim izni verilmedi.',
                                    'Timers saved. Notification permission was not granted.',
                                  ),
                          ),
                        ),
                      );
                    },
              child: Text(
                saving
                    ? l('Kaydediliyor…', 'Saving…')
                    : l('Ayarları kaydet', 'Save settings'),
              ),
            ),
          ),
          SizedBox(height: 16),
          TextButton.icon(
            onPressed: () => showPrivacy(context),
            icon: const Icon(Icons.privacy_tip_outlined),
            label: Text(l('Gizlilik ve destek', 'Privacy and support')),
          ),
          Center(
            child: TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'POMİVERSAL',
                applicationVersion: '2.6',
              ),
              child: Text(
                l('POMİVERSAL 2.6 · Lisanslar', 'POMİVERSAL 2.6 · Licenses'),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _slider(
    String label,
    int value,
    int min,
    int max,
    void Function(int) update, {
    String? unit,
  }) => Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: TextStyle(fontSize: 15))),
            SizedBox(width: 12),
            Text(
              '$value ${unit ?? l('dk', 'min')}',
              style: TextStyle(color: warm, fontSize: 14),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: max - min,
          label: '$value ${unit ?? l('dk', 'min')}',
          onChanged: saving ? null : (v) => setState(() => update(v.round())),
        ),
      ],
    ),
  );
}
