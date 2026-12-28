import '../l10n/language.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../domain/focus_state.dart';
import '../data/break_story.dart';
import 'notifications.dart';
import 'store.dart';

class FocusController extends ChangeNotifier {
  final FocusStore store;
  final SessionNotifications notifications;
  final DateTime Function() now;
  final bool automaticTick;
  FocusState state = FocusState();
  bool loaded = false;
  bool busy = false;
  String? error;
  String? message;
  int completionSerial = 0;
  Timer? _timer;
  bool _disposed = false;
  bool _foreground = true;
  int _ticks = 0;
  Future<void> _writes = Future.value();
  Future<void> _alerts = Future.value();

  FocusController({
    required this.store,
    required this.notifications,
    DateTime Function()? now,
    this.automaticTick = true,
  }) : now = now ?? DateTime.now;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> initialize() async {
    try {
      state = await store.load();
      AppLanguage.instance.configure(state.settings.language);
      state.sync(now());
      loaded = true;
      await persist();
      if (automaticTick && !_disposed) {
        _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
      }
      try {
        await notifications.initialize();
        await _updateNotification();
      } catch (_) {
        error = l(
          'Bildirim hazırlanamadı. Sayaç çalışmaya devam eder.',
          'Notifications could not be prepared. Your timer still works.',
        );
      }
    } catch (_) {
      error = l(
        'Kayıt açılamadı. Verilerin korunuyor; yeniden dene.',
        'Your save could not be opened. Your data is preserved; try again.',
      );
    }
    _notify();
  }

  void _handleCompletion(SessionMode finished, int completedDurationMs) {
    completionSerial++;
    final minutes = (completedDurationMs / 60000).round();
    message = finished == SessionMode.focus
        ? l(
            '${returnHomeMessage(state)}\n$minutes dakikalık emeğin yolculuğuna eklendi.',
            '${returnHomeMessage(state)}\nYour journey now includes $minutes more minutes of effort.',
          )
        : l(
            'Dünya’daki dinlenme tamamlandı. Hazırsan yeni bir keşfe çıkalım.',
            'Your rest on Earth is over. Let’s explore again when you are ready.',
          );
  }

  void tick() {
    if (!loaded || _disposed) return;
    final currentDurationMs = state.sessionDurationMs;
    final finished = state.sync(now());
    if (finished != null) {
      _handleCompletion(finished, currentDurationMs);
      unawaited(persist());
      // Keep the native completion notification visible while the app is away.
      // Returning to the app clears it through lifecycle().
      if (_foreground) unawaited(_updateNotification());
    } else if (state.running && ++_ticks % 5 == 0) {
      unawaited(persist());
    }
    _notify();
  }

  Future<void> toggle() async {
    if (!loaded || busy) return;
    busy = true;
    try {
      if (state.running) {
        final currentDurationMs = state.sessionDurationMs;
        final finished = state.pause(now());
        if (finished != null) _handleCompletion(finished, currentDurationMs);
      } else {
        state.start(now());
      }
      _notify();
      await persist();
      await _updateNotification();
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> reset() async {
    if (busy) return;
    busy = true;
    try {
      state.reset(now());
      _notify();
      await persist();
      await _updateNotification();
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> skipBreak() async {
    if (busy) return;
    busy = true;
    try {
      state.skipBreak(now());
      _notify();
      await persist();
      await _updateNotification();
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<bool> updateSettings(FocusSettings settings) async {
    if (busy) return false;
    busy = true;
    _notify();
    var granted = true;
    try {
      try {
        if (settings.notifications && !state.settings.notifications) {
          granted = await notifications.requestPermission();
          settings.notifications = granted;
          if (!granted) {
            message = l(
              'Bildirim izni verilmedi. Diğer ayarlar kaydedildi.',
              'Notification permission was not granted. Your other settings were saved.',
            );
          }
        }
      } catch (_) {
        settings.notifications = false;
        granted = false;
        message = l(
          'Bildirim açılamadı. Diğer ayarlar kaydedildi.',
          'Notifications could not be enabled. Your other settings were saved.',
        );
      }
      final currentDurationMs = state.sessionDurationMs;
      final finished = state.sync(now());
      if (finished != null) _handleCompletion(finished, currentDurationMs);
      state.updateSettings(settings);
      AppLanguage.instance.configure(settings.language);
      await persist();
      await _updateNotification();
      return granted;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> persist() {
    // Freeze before awaiting and serialize writes to prevent older snapshots winning.
    final snapshot =
        jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>;
    _writes = _writes.then((_) async {
      try {
        await store.save(snapshot);
      } catch (_) {
        error = l(
          'Son değişiklik kaydedilemedi. Uygulamayı kapatmadan yeniden dene.',
          'Your latest change could not be saved. Try again before closing the app.',
        );
        _notify();
      }
    });
    return _writes;
  }

  Future<void> retrySave() async {
    error = null;
    await persist();
    await _updateNotification();
    _notify();
  }

  Future<void> _updateNotification() {
    // Re-read current state when dequeued: rapid pause/start cannot leave stale alarms.
    _alerts = _alerts.then((_) async {
      try {
        final end = state.deadline;
        if (state.settings.notifications && end != null) {
          await notifications.schedule(
            end,
            focus: state.mode == SessionMode.focus,
          );
        } else {
          await notifications.cancel();
        }
      } catch (_) {
        error = l(
          'Oturum bildirimi ayarlanamadı. Bildirim izinlerini kontrol et.',
          'Your session alert could not be scheduled. Check notification permissions.',
        );
        _notify();
      }
    });
    return _alerts;
  }

  void lifecycle({required bool foreground}) {
    _foreground = foreground;
    if (!loaded) return;
    tick();
    unawaited(persist());
    if (foreground) unawaited(_updateNotification());
  }

  Future<void> refreshLanguage() async {
    AppLanguage.instance.configure(state.settings.language);
    if (loaded && state.running) await _updateNotification();
    _notify();
  }

  bool get foreground => _foreground;
  void clearMessage() {
    message = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}