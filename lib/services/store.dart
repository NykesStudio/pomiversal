import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/focus_state.dart';

abstract class FocusStore {
  Future<FocusState> load();
  Future<void> save(Map<String, dynamic> snapshot);
}

class PreferencesStore implements FocusStore {
  static const storageKey = 'aethel_state_v2';

  @override
  Future<FocusState> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(storageKey);
    if (raw != null) {
      // Do not silently overwrite an unreadable save with a new account.
      return FocusState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    final s = FocusState();
    final level = bounded(p.getInt('tamamlananSeviye'), 1, 1, 30);
    final prestige = bounded(p.getInt('prestijSeviyesi'), 0, 0, 100000);
    s.completedFocus = prestige * 30 + level - 1;
    s.sessionDestination = level;
    s.totalMs =
        bounded(p.getInt('toplamOdaklanilanSaniye'), 0, 0, 9007199254740) *
        1000;
    final day = p.getString('son_kayit_gun');
    final parsed = day?.split('-');
    if (parsed != null && parsed.length == 3) {
      final year = int.tryParse(parsed[0]);
      final month = int.tryParse(parsed[1]);
      final date = int.tryParse(parsed[2]);
      if (year != null && month != null && date != null) {
        s.dailyMs[dayKey(DateTime(year, month, date))] =
            bounded(p.getInt('bugunOdaklanilanSaniye'), 0, 0, 86400) * 1000;
      }
    }
    s.mode = p.getInt('suankiModIndex') == 1
        ? SessionMode.shortBreak
        : SessionMode.focus;
    s.sessionDurationMs = s.settings.durationMs(s.mode);
    s.remainingMs =
        bounded(
          p.getInt('kalanSaniye'),
          s.sessionDurationMs ~/ 1000,
          1,
          s.sessionDurationMs ~/ 1000,
        ) *
        1000;
    s.preserveLegacyDiscoveries();
    // Legacy saves contain no running flag or deadline, so resume them paused.
    await save(s.toJson());
    return s;
  }

  @override
  Future<void> save(Map<String, dynamic> snapshot) async {
    final p = await SharedPreferences.getInstance();
    final ok = await p.setString(storageKey, jsonEncode(snapshot));
    if (!ok) throw StateError('Oturum kaydedilemedi.');
  }
}
