import '../l10n/language.dart';

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../data/break_story.dart';
import '../domain/focus_state.dart';
import '../services/focus_controller.dart';
import 'cosmic_scene.dart';
import 'discovery_arrival.dart';
import 'panels.dart';
import 'theme.dart';

class HomeScreen extends StatefulWidget {
  final FocusController controller;
  const HomeScreen({super.key, required this.controller});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _tab = 0;
  int _completion = 0;
  final _planetAnchor = GlobalKey();
  KozmikCisim? _arrival;
  int? _lastPresented;
  bool _arrivalQueued = false;

  void _queueArrival() {
    if (_arrivalQueued) return;
    _arrivalQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _arrivalQueued = false;
      if (!mounted ||
          !controller.loaded ||
          _tab != 0 ||
          !controller.foreground) {
        return;
      }
      final s = controller.state;
      if (s.mode != SessionMode.focus || _arrival != null) return;
      if (_lastPresented == s.sessionDestination) return;
      _lastPresented = s.sessionDestination;
      if (s.running ||
          s.settings.reduceMotion ||
          s.settings.arrivalStyle == 0 ||
          MediaQuery.disableAnimationsOf(context)) {
        return;
      }
      setState(() => _arrival = katalog[s.sessionDestination - 1]);
    });
  }

  Rect _arrivalDestination() {
    final object = _planetAnchor.currentContext?.findRenderObject();
    if (object is RenderBox && object.hasSize) {
      return object.localToGlobal(Offset.zero) & object.size;
    }
    final size = MediaQuery.sizeOf(context);
    return Rect.fromCenter(
      center: Offset(size.width / 2, size.height * .3),
      width: 220,
      height: 220,
    );
  }

  FocusController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controller.addListener(_notice);
  }

  void _notice() {
    if (!mounted) return;
    if (_completion != controller.completionSerial) {
      _completion = controller.completionSerial;
      if (controller.foreground) HapticFeedback.mediumImpact();
    }
    final text = controller.message;
    if (text != null && controller.foreground) {
      controller.clearMessage();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(text)));
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    controller.lifecycle(foreground: state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    controller.removeListener(_notice);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      if (!controller.loaded) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: controller.error == null
                  ? CircularProgressIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(controller.error!, textAlign: TextAlign.center),
                        SizedBox(height: 20),
                        FilledButton(
                          onPressed: () {
                            controller.error = null;
                            controller.initialize();
                          },
                          child: Text(l('Yeniden dene', 'Try again')),
                        ),
                      ],
                    ),
            ),
          ),
        );
      }
      final s = controller.state;
      final body = katalog[s.sessionDestination - 1];
      final resting = s.mode != SessionMode.focus;
      final accent = resting ? Color(0xFF93BDED) : body.isikRengi;
      _queueArrival();
      return Stack(
        children: [
          Scaffold(
            body: Stack(
              children: [
                Positioned.fill(child: StarField(accent: accent)),
                SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(24, 8, 16, 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.blur_circular_rounded,
                              color: warm,
                              size: 26,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'POMİVERSAL',
                                  style: TextStyle(
                                    fontSize: 18,
                                    letterSpacing: 4,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: l(
                                'Süreler ve ayarlar',
                                'Timers and settings',
                              ),
                              onPressed: () =>
                                  showSettings(context, controller),
                              icon: Icon(Icons.tune_rounded, size: 22),
                            ),
                          ],
                        ),
                      ),
                      if (controller.error != null)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: MaterialBanner(
                            content: Text(
                              controller.error!,
                              style: TextStyle(fontSize: 13),
                            ),
                            backgroundColor: surface,
                            actions: [
                              TextButton(
                                onPressed: controller.retrySave,
                                child: Text(l('Tekrar dene', 'Retry')),
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: switch (_tab) {
                          0 => _focus(s, body, accent),
                          1 => AtlasPanel(controller: controller),
                          _ => JournalPanel(controller: controller),
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tab,
              height: 72,
              onDestinationSelected: (i) => setState(() => _tab = i),
              destinations: [
                NavigationDestination(
                  icon: Icon(Icons.timelapse_rounded),
                  label: l('Odak', 'Focus'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.auto_awesome_outlined),
                  label: 'Atlas',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_rounded),
                  label: l('Günlük', 'Journal'),
                ),
              ],
            ),
          ),
          if (_arrival != null)
            Positioned.fill(
              child: DiscoveryArrival(
                key: ValueKey(_arrival!.seviyeNo),
                body: _arrival!,
                destination: _arrivalDestination,
                flightDuration: Duration(
                  milliseconds: s.settings.arrivalStyle == 1 ? 1800 : 5600,
                ),
                onFinished: () {
                  if (mounted) setState(() => _arrival = null);
                },
              ),
            ),
        ],
      );
    },
  );

  Widget _focus(FocusState s, KozmikCisim body, Color accent) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= 720;
      final compact = wide && box.maxHeight < 480;
      final resting = s.mode != SessionMode.focus;
      final sceneSize = math.min(
        wide
            ? (compact
                  ? (resting
                        ? (box.maxHeight * .32).clamp(64.0, 100.0)
                        : (box.maxHeight * .60).clamp(100.0, 180.0))
                  : 330.0)
            : (box.maxHeight * .31).clamp(170.0, 230.0),
        box.maxWidth - 64,
      );
      final quiet = s.running && s.mode == SessionMode.focus;
      final hero = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (wide && !compact)
            Text(
              resting
                  ? l('KEŞİFTEN EVE DÖNÜŞ', 'HOME FROM EXPLORING')
                  : l(
                      'KÜÇÜK ADIMLAR, BÜYÜK KEŞİFLER.',
                      'SMALL STEPS, GREAT DISCOVERIES.',
                    ),
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 11, letterSpacing: 1.8),
            ),
          if (wide && !compact) SizedBox(height: 18),
          SizedBox(
            key: _planetAnchor,
            child: Opacity(
              opacity: _arrival == null ? 1 : 0,
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 600),
                child: CosmicScene(
                  key: ValueKey('${body.seviyeNo}_$resting'),
                  body: resting ? dunya : body,
                  size: sceneSize,
                  progress: s.progress,
                  focusing: quiet,
                  resting: resting,
                  reduceMotion: s.settings.reduceMotion,
                  onDetails: quiet || resting
                      ? null
                      : () => showBodyDetails(context, body, s.unlocked),
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 4 : 12),
          Text(
            resting ? l('Dünya · Evimiz', 'Earth · Home') : body.isim,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 22 : 30,
              fontWeight: FontWeight.w500,
              letterSpacing: -.8,
            ),
          ),
          SizedBox(height: 6),
          Text(
            resting
                ? returnHomeMessage(s)
                : l(
                    '${body.tur} · Keşif ${body.seviyeNo} / 30',
                    '${body.tur} · Discovery ${body.seviyeNo} / 30',
                  ),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: muted),
          ),
          if (resting) ...[
            SizedBox(height: compact ? 6 : 12),
            Text(
              breakMotivation(s),
              key: Key('break-motivation'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: accent, height: 1.5),
            ),
          ],
          SizedBox(height: compact ? 4 : 12),
        ],
      );
      final controls = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              Text(
                resting
                    ? (s.mode == SessionMode.longBreak
                          ? l('Uzun mola', 'Long break')
                          : l('Kısa mola', 'Short break'))
                    : l(
                        'Odak · ${s.cyclePosition + 1}. oturum',
                        'Focus · Session ${s.cyclePosition + 1}',
                      ),
                style: TextStyle(color: accent, fontSize: 13),
              ),
              if (!s.running && s.hasProgress)
                Text(
                  l('· Duraklatıldı', '· Paused'),
                  style: TextStyle(color: muted, fontSize: 13),
                ),
            ],
          ),
          SizedBox(height: 6),
          Semantics(
            label: l(
              'Kalan süre ${s.remainingSeconds ~/ 60} dakika ${s.remainingSeconds % 60} saniye',
              'Time left: ${s.remainingSeconds ~/ 60} min ${s.remainingSeconds % 60} sec',
            ),
            child: ExcludeSemantics(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  clockLabel(s.remainingSeconds),
                  style: TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: compact ? 48 : 64,
                    letterSpacing: -3,
                    fontFeatures: [ui.FontFeature.tabularFigures()],
                    height: 1.20,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 8),
          if (!compact && !quiet)
            Text(
              resting
                  ? l(
                      'Hazır olduğunda yeni bir keşfe çıkacağız.',
                      'We will explore again when you are ready.',
                    )
                  : s.unlocked < 30
                  ? l(
                      '${katalog[s.unlocked].isim} için ${(s.focusMsUntil(s.unlocked + 1) / 60000).ceil()} dk odak',
                      '${(s.focusMsUntil(s.unlocked + 1) / 60000).ceil()} min of focus to reach ${katalog[s.unlocked].isim}',
                    )
                  : l(
                      'Yeni ufuk hedeflerin yolculuk günlüğünde.',
                      'Find your next horizons in the journey journal.',
                    ),
              style: TextStyle(fontSize: 12, color: muted),
              textAlign: TextAlign.center,
            ),
          SizedBox(height: compact ? 4 : 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: Key('toggle-timer'),
              style: FilledButton.styleFrom(
                backgroundColor: quiet
                    ? Color(0xFF223043)
                    : Color.lerp(accent, Color(0xFFFFE5CE), .30),
                foregroundColor: quiet ? ink : Color(0xFF11151D),
              ),
              onPressed: controller.busy ? null : controller.toggle,
              icon: Icon(
                s.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
              ),
              label: Text(
                s.running
                    ? l('Duraklat', 'Pause')
                    : s.hasProgress
                    ? l('Devam et', 'Resume')
                    : resting
                    ? l('Dinlenmeye başla', 'Start resting')
                    : l('Odaklanmayı başlat', 'Start focusing'),
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton.icon(
                onPressed: controller.busy || (!s.running && !s.hasProgress)
                    ? null
                    : _reset,
                icon: Icon(Icons.restart_alt_rounded, size: 17),
                label: Text(l('Sıfırla', 'Reset')),
              ),
              if (resting)
                TextButton(
                  onPressed: controller.busy ? null : controller.skipBreak,
                  child: Text(l('Rotaya dön', 'Return to the route')),
                ),
            ],
          ),
          SizedBox(height: 12),
          if (compact)
            Text(
              l(
                'Bugün ${durationLabel(s.todayMs(controller.now()))} · ${s.todaySessions(controller.now())} oturum',
                'Today: ${durationLabel(s.todayMs(controller.now()))} · Sessions: ${s.todaySessions(controller.now())}',
              ),
              style: TextStyle(color: muted, fontSize: 12),
            ),
          if (!compact && !quiet)
            Panel(
              padding: EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l('BUGÜNKÜ YOLCULUK', 'TODAY’S JOURNEY'),
                              style: TextStyle(
                                color: muted,
                                fontSize: 10,
                                letterSpacing: 1.5,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              l(
                                '${durationLabel(s.todayMs(controller.now()))} odak',
                                '${durationLabel(s.todayMs(controller.now()))} of focus',
                              ),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        l(
                          '${s.todaySessions(controller.now())} / ${s.settings.dailyGoal}\noturum',
                          '${s.todaySessions(controller.now())} / ${s.settings.dailyGoal}\nsessions',
                        ),
                        textAlign: TextAlign.right,
                        style: TextStyle(fontSize: 13, color: muted),
                      ),
                    ],
                  ),
                  SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value:
                          (s.todaySessions(controller.now()) /
                                  s.settings.dailyGoal)
                              .clamp(0, 1),
                      minHeight: 4,
                      color: accent,
                      backgroundColor: line,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
      return SingleChildScrollView(
        key: PageStorageKey('focus-scroll'),
        padding: EdgeInsets.fromLTRB(
          wide ? 48 : 28,
          compact ? 4 : (wide ? 28 : 14),
          wide ? 48 : 28,
          compact ? 8 : 24,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 1040),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: hero),
                      SizedBox(width: 56),
                      Expanded(child: controls),
                    ],
                  )
                : ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 430),
                    child: Column(
                      children: [hero, SizedBox(height: 8), controls],
                    ),
                  ),
          ),
        ),
      );
    },
  );

  Future<void> _reset() async {
    final reset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l('Oturum sıfırlansın mı?', 'Reset this session?')),
        content: Text(
          l(
            'Odaklandığın süre günlükte kalır ve keşiflere sayılır. Oturum kısmi çalışma olarak kaydedilir.',
            'Your focus time stays in your journal and counts toward discoveries. This session will be saved as partial work.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l('Vazgeç', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l('Sıfırla', 'Reset')),
          ),
        ],
      ),
    );
    if (reset == true) await controller.reset();
  }
}
