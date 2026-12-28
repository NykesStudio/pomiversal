import 'dart:math' as math;

enum SessionMode { focus, shortBreak, longBreak }

String dayKey(DateTime value) =>
    '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

int bounded(dynamic value, int fallback, int min, int max) =>
    value is num ? value.toInt().clamp(min, max) : fallback;

class FocusSettings {
  int focusMinutes;
  int shortMinutes;
  int longMinutes;
  int longEvery;
  int dailyGoal;
  bool reduceMotion;
  bool notifications;
  int arrivalStyle;
  String language;

  FocusSettings({
    this.focusMinutes = 25,
    this.shortMinutes = 5,
    this.longMinutes = 15,
    this.longEvery = 4,
    this.dailyGoal = 4,
    this.reduceMotion = false,
    this.notifications = false,
    this.arrivalStyle = 2,
    this.language = 'system',
  });

  factory FocusSettings.fromJson(Map<String, dynamic> j) => FocusSettings(
    focusMinutes: bounded(j['focus'], 25, 1, 120),
    shortMinutes: bounded(j['short'], 5, 1, 30),
    longMinutes: bounded(j['long'], 15, 5, 60),
    longEvery: bounded(j['every'], 4, 2, 8),
    dailyGoal: bounded(j['goal'], 4, 1, 12),
    reduceMotion: j['motion'] == true,
    notifications: j['notifications'] == true,
    arrivalStyle: bounded(j['arrivalStyle'], 2, 0, 2),
    language: ['system', 'tr', 'en'].contains(j['language'])
        ? j['language'] as String
        : 'system',
  );

  Map<String, dynamic> toJson() => {
    'focus': focusMinutes,
    'short': shortMinutes,
    'long': longMinutes,
    'every': longEvery,
    'goal': dailyGoal,
    'motion': reduceMotion,
    'notifications': notifications,
    'arrivalStyle': arrivalStyle,
    'language': language,
  };

  int durationMs(SessionMode mode) => switch (mode) {
    SessionMode.focus => focusMinutes * 60000,
    SessionMode.shortBreak => shortMinutes * 60000,
    SessionMode.longBreak => longMinutes * 60000,
  };
}

class SessionRecord {
  final DateTime startedAt;
  final DateTime endedAt;
  final int focusMs;
  final int destination;
  final bool completed;
  const SessionRecord({
    required this.startedAt,
    required this.endedAt,
    required this.focusMs,
    required this.destination,
    required this.completed,
  });
  Map<String, dynamic> toJson() => {
    'start': startedAt.toIso8601String(),
    'end': endedAt.toIso8601String(),
    'ms': focusMs,
    'destination': destination,
    'completed': completed,
  };
  factory SessionRecord.fromJson(Map<String, dynamic> j) => SessionRecord(
    startedAt: DateTime.parse(j['start'] as String).toLocal(),
    endedAt: DateTime.parse(j['end'] as String).toLocal(),
    focusMs: bounded(j['ms'], 0, 0, 7200000),
    destination: bounded(j['destination'], 1, 1, 30),
    completed: j['completed'] == true,
  );
}

/// Pure timer model. Ticks only refresh the display; wall-clock deadlines own time.
class FocusState {
  FocusSettings settings;
  SessionMode mode = SessionMode.focus;
  late int remainingMs;
  late int sessionDurationMs;
  int totalMs = 0;
  static const discoveryStepMs = 25 * 60000;
  int legacyExplorationCreditMs = 0;
  final Set<String> earnedBadges = {};
  int completedFocus = 0;
  int sessionDestination = 1;
  DateTime? deadline;
  DateTime? accountedAt;
  DateTime? sessionStartedAt;
  final Map<String, int> dailyMs = {};
  final Map<String, int> dailySessions = {};
  final List<SessionRecord> history = [];

  FocusState({FocusSettings? settings})
    : settings = settings ?? FocusSettings() {
    remainingMs = this.settings.durationMs(mode);
    sessionDurationMs = remainingMs;
  }

  bool get running => deadline != null;
  bool get hasProgress => remainingMs != sessionDurationMs;
  int get remainingSeconds => (remainingMs / 1000).ceil();
  double get progress => (1 - remainingMs / sessionDurationMs).clamp(0, 1);
  int get explorationMs => totalMs + legacyExplorationCreditMs;
  int get unlocked => math.min(30, 1 + explorationMs ~/ discoveryStepMs);
  int focusMsUntil(int coordinate) =>
      math.max(0, (coordinate - 1) * discoveryStepMs - explorationMs);
  int get deepSpaceMs => math.max(0, explorationMs - 29 * discoveryStepMs);
  int get nextDestination => unlocked == 30 && deepSpaceMs >= discoveryStepMs
      ? completedFocus % 30 + 1
      : unlocked;

  void preserveLegacyDiscoveries() {
    final oldUnlocked = math.max(
      sessionDestination,
      math.min(30, completedFocus + 1),
    );
    legacyExplorationCreditMs = math.max(
      0,
      (oldUnlocked - 1) * discoveryStepMs - totalMs,
    );
  }

  static DateTime weekStart(DateTime day) =>
      DateTime(day.year, day.month, day.day - day.weekday + 1);
  int weekFocusMs(DateTime day) {
    final monday = weekStart(day);
    return List.generate(
      7,
      (i) =>
          dailyMs[dayKey(
            DateTime(monday.year, monday.month, monday.day + i),
          )] ??
          0,
    ).fold(0, (a, b) => a + b);
  }

  int weekActiveDays(DateTime day) {
    final monday = weekStart(day);
    return List.generate(
      7,
      (i) =>
          dailyMs[dayKey(
            DateTime(monday.year, monday.month, monday.day + i),
          )] ??
          0,
    ).where((ms) => ms >= 60000).length;
  }

  void _awardWeek(DateTime day) {
    final key = dayKey(weekStart(day));
    final daysBadge = 'week:$key:days';
    final timeBadge = 'week:$key:time';
    if (!earnedBadges.contains(daysBadge) && weekActiveDays(day) >= 3) {
      earnedBadges.add(daysBadge);
    }
    if (!earnedBadges.contains(timeBadge) && weekFocusMs(day) >= 60 * 60000) {
      earnedBadges.add(timeBadge);
    }
  }

  int get prestige => completedFocus ~/ 30;
  int get cyclePosition => completedFocus % settings.longEvery;
  int todayMs(DateTime now) => dailyMs[dayKey(now)] ?? 0;
  int todaySessions(DateTime now) => dailySessions[dayKey(now)] ?? 0;

  void start(DateTime now) {
    if (running) return;
    sessionStartedAt ??= now;
    accountedAt = now;
    deadline = now.add(Duration(milliseconds: remainingMs));
  }

  /// Returns the mode that just completed. Never auto-starts an unattended break.
  SessionMode? sync(DateTime now) {
    final end = deadline;
    final cursor = accountedAt;
    if (end == null || cursor == null) return null;
    if (now.isBefore(cursor)) {
      // Preserve remaining work if the system clock is moved backwards.
      deadline = now.add(Duration(milliseconds: remainingMs));
      accountedAt = now;
      return null;
    }
    // Derive the remainder from the absolute deadline, not a sum of rounded
    // tick deltas. Fractional milliseconds must not accumulate at 00:01.
    // This also repairs v2 saves whose cursor already reached the deadline.
    final microsLeft = end.difference(now).inMicroseconds;
    final nextRemaining = microsLeft <= 0
        ? 0
        : ((microsLeft + 999) ~/ 1000).clamp(0, remainingMs);
    final delta = remainingMs - nextRemaining;
    final creditStart = end.subtract(Duration(milliseconds: remainingMs));
    final until = end.subtract(Duration(milliseconds: nextRemaining));
    if (mode == SessionMode.focus && delta > 0) {
      totalMs += delta;
      _creditDays(creditStart, delta);
    }
    remainingMs = nextRemaining;
    accountedAt = until;
    if (remainingMs > 0) return null;
    final finished = mode;
    if (finished == SessionMode.focus) {
      _record(until, completed: true);
      completedFocus++;
      dailySessions.update(dayKey(until), (n) => n + 1, ifAbsent: () => 1);
      mode = completedFocus % settings.longEvery == 0
          ? SessionMode.longBreak
          : SessionMode.shortBreak;
    } else {
      mode = SessionMode.focus;
    }
    _prepare();
    return finished;
  }

  void _creditDays(DateTime start, int delta) {
    var cursor = DateTime.fromMillisecondsSinceEpoch(
      start.millisecondsSinceEpoch,
    );
    var left = delta;
    while (left > 0) {
      // Calendar midnight, not a fixed 24-hour duration (DST safe).
      final midnight = DateTime(cursor.year, cursor.month, cursor.day + 1);
      final part = math.min(left, midnight.difference(cursor).inMilliseconds);
      if (part <= 0) break;
      dailyMs.update(dayKey(cursor), (n) => n + part, ifAbsent: () => part);
      _awardWeek(cursor);
      cursor = cursor.add(Duration(milliseconds: part));
      left -= part;
    }
  }

  SessionMode? pause(DateTime now) {
    final finished = sync(now);
    deadline = null;
    accountedAt = null;
    return finished;
  }

  void reset(DateTime now) {
    final finished = pause(now);
    if (finished == null && mode == SessionMode.focus && hasProgress) {
      _record(now, completed: false);
    }
    _prepare();
  }

  void skipBreak(DateTime now) {
    if (mode == SessionMode.focus) return;
    pause(now);
    mode = SessionMode.focus;
    _prepare();
  }

  void updateSettings(FocusSettings next) {
    final fresh = !running && !hasProgress;
    settings = next;
    if (fresh) _prepare();
  }

  void _record(DateTime end, {required bool completed}) {
    history.insert(
      0,
      SessionRecord(
        startedAt: sessionStartedAt ?? end,
        endedAt: end,
        focusMs: sessionDurationMs - remainingMs,
        destination: sessionDestination,
        completed: completed,
      ),
    );
    // Daily aggregates are retained even when old detail records are trimmed.
    if (history.length > 1000) history.removeRange(1000, history.length);
  }

  void _prepare() {
    deadline = null;
    accountedAt = null;
    sessionStartedAt = null;
    sessionDestination = nextDestination;
    sessionDurationMs = settings.durationMs(mode);
    remainingMs = sessionDurationMs;
  }

  Map<String, dynamic> toJson() => {
    'version': 3,
    'legacyExplorationCredit': legacyExplorationCreditMs,
    'badges': earnedBadges.toList(),
    'settings': settings.toJson(),
    'mode': mode.index,
    'remaining': remainingMs,
    'duration': sessionDurationMs,
    'total': totalMs,
    'completed': completedFocus,
    'destination': sessionDestination,
    'deadline': deadline?.toIso8601String(),
    'accounted': accountedAt?.toIso8601String(),
    'started': sessionStartedAt?.toIso8601String(),
    'days': dailyMs,
    'counts': dailySessions,
    'history': history.map((e) => e.toJson()).toList(),
  };

  factory FocusState.fromJson(Map<String, dynamic> j) {
    final s = FocusState(
      settings: FocusSettings.fromJson(
        Map<String, dynamic>.from(j['settings'] as Map? ?? {}),
      ),
    );
    s.mode = SessionMode.values[bounded(j['mode'], 0, 0, 2)];
    s.sessionDurationMs = bounded(
      j['duration'],
      s.settings.durationMs(s.mode),
      1000,
      7200000,
    );
    s.remainingMs = bounded(
      j['remaining'],
      s.sessionDurationMs,
      0,
      s.sessionDurationMs,
    );
    s.totalMs = bounded(j['total'], 0, 0, 9007199254740991);
    s.completedFocus = bounded(j['completed'], 0, 0, 10000000);
    s.sessionDestination = bounded(j['destination'], 1, 1, 30);
    if (j['legacyExplorationCredit'] is num) {
      s.legacyExplorationCreditMs = bounded(
        j['legacyExplorationCredit'],
        0,
        0,
        29 * discoveryStepMs,
      );
    } else {
      s.preserveLegacyDiscoveries();
    }
    DateTime? date(dynamic v) =>
        v is String ? DateTime.tryParse(v)?.toLocal() : null;
    s.deadline = date(j['deadline']);
    s.accountedAt = date(j['accounted']);
    s.sessionStartedAt = date(j['started']);
    if (s.deadline == null ||
        s.accountedAt == null ||
        s.deadline!.isBefore(s.accountedAt!)) {
      s.deadline = null;
      s.accountedAt = null;
      if (s.remainingMs == 0) s._prepare();
    }
    void readCounts(dynamic raw, Map<String, int> target) {
      if (raw is Map) {
        for (final entry in raw.entries) {
          if (entry.key is String && entry.value is num) {
            target[entry.key as String] = bounded(
              entry.value,
              0,
              0,
              9007199254740991,
            );
          }
        }
      }
    }

    readCounts(j['days'], s.dailyMs);
    readCounts(j['counts'], s.dailySessions);
    if (j['history'] is List) {
      for (final item in (j['history'] as List).take(1000)) {
        try {
          s.history.add(
            SessionRecord.fromJson(Map<String, dynamic>.from(item as Map)),
          );
        } on FormatException {
          continue;
        } on TypeError {
          continue;
        }
      }
    }
    if (j['badges'] is List) {
      s.earnedBadges.addAll(
        (j['badges'] as List).whereType<String>().where(
          (v) => RegExp(r'^week:\d{4}-\d{2}-\d{2}:(days|time)$').hasMatch(v),
        ),
      );
    }
    for (final key in s.dailyMs.keys) {
      final date = DateTime.tryParse(key);
      if (date != null) s._awardWeek(date);
    }
    return s;
  }
}