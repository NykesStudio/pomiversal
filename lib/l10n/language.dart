import 'package:flutter/widgets.dart';

class AppLanguage extends ChangeNotifier {
  static final instance = AppLanguage();
  String code = 'tr';
  void configure(String preference) {
    final system =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    final next = preference == 'system'
        ? (system == 'tr' ? 'tr' : 'en')
        : preference;
    if (code == next) return;
    code = next;
    notifyListeners();
  }
}

String l(String turkish, String english) =>
    AppLanguage.instance.code == 'tr' ? turkish : english;
