import 'dart:convert';

import 'package:kozmik_pomodoro/domain/focus_state.dart';
import 'package:kozmik_pomodoro/services/store.dart';
import 'package:kozmik_pomodoro/services/notifications.dart';

class MemoryStore implements FocusStore {
  Map<String, dynamic> data;
  bool fail = false;
  MemoryStore(FocusState state) : data = state.toJson();
  @override
  Future<FocusState> load() async => FocusState.fromJson(data);
  @override
  Future<void> save(Map<String, dynamic> snapshot) async {
    if (fail) throw StateError('Storage unavailable');
    data = jsonDecode(jsonEncode(snapshot)) as Map<String, dynamic>;
  }
}

class FakeNotifications implements SessionNotifications {
  bool allowed = true;
  DateTime? scheduled;
  int requested = 0;
  @override
  bool get supported => true;
  @override
  Future<void> initialize() async {}
  @override
  Future<void> cancel() async {
    scheduled = null;
  }

  @override
  Future<bool> requestPermission() async {
    requested++;
    return allowed;
  }

  @override
  Future<void> schedule(DateTime deadline, {required bool focus}) async {
    scheduled = deadline;
  }
}
