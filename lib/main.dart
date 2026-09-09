import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'services/focus_controller.dart';
import 'l10n/language.dart';

import 'package:flutter_localizations/flutter_localizations.dart';

import 'services/notifications.dart';
import 'services/store.dart';
import 'ui/home.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Space Grotesk',
    ], await rootBundle.loadString('assets/fonts/SpaceGrotesk-LICENSE.txt'));
    yield LicenseEntryWithLineBreaks([
      'Space Mono',
    ], await rootBundle.loadString('assets/fonts/SpaceMono-LICENSE.txt'));
  });
  runApp(const AethelApp());
}

class AethelApp extends StatefulWidget {
  final FocusController? controller;
  const AethelApp({super.key, this.controller});
  @override
  State<AethelApp> createState() => _AethelAppState();
}

class _AethelAppState extends State<AethelApp> with WidgetsBindingObserver {
  late final FocusController controller =
      widget.controller ??
      FocusController(
        store: PreferencesStore(),
        notifications: LocalSessionNotifications(),
      );
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!controller.loaded) controller.initialize();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppLanguage.instance,
    builder: (context, child) => MaterialApp(
      title: l('POMİVERSAL • Kozmik Odak', 'POMİVERSAL • Cosmic Focus'),
      locale: Locale(AppLanguage.instance.code),
      supportedLocales: const [Locale('tr'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: aethelTheme(),
      home: HomeScreen(controller: controller),
    ),
  );
  @override
  void didChangeLocales(List<Locale>? locales) {
    controller.refreshLanguage();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.controller == null) controller.dispose();
    super.dispose();
  }
}
