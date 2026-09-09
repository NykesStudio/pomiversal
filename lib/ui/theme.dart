import '../l10n/language.dart';

import 'package:flutter/material.dart';

const ink = Color(0xFFF2F0EA);
const muted = Color(0xFFA5AFBF);
const surface = Color(0xFF111A28);
const line = Color(0xFF273242);
const warm = Color(0xFFEBA57A);

ThemeData aethelTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: warm,
    brightness: Brightness.dark,
    surface: const Color(0xFF080D17),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme.copyWith(
      primary: warm,
      onPrimary: const Color(0xFF17100C),
    ),
    scaffoldBackgroundColor: const Color(0xFF080D17),
    fontFamily: 'SpaceGrotesk',
    textTheme: ThemeData.dark().textTheme.apply(
      fontFamily: 'SpaceGrotesk',
      bodyColor: ink,
      displayColor: ink,
    ),
    iconTheme: const IconThemeData(color: muted),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
          fontFamily: 'SpaceGrotesk',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        side: const BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        foregroundColor: ink,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: muted,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Color(0xFF101826),
      showDragHandle: true,
      dragHandleColor: line,
    ),
    dialogTheme: const DialogThemeData(backgroundColor: surface),
    dividerTheme: const DividerThemeData(color: line),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xF2080D17),
      indicatorColor: warm.withValues(alpha: .13),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          color: states.contains(WidgetState.selected) ? ink : muted,
        ),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: surface.withValues(alpha: .8),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: line),
    ),
    child: child,
  );
}

String durationLabel(int ms) {
  final minutes = ms ~/ 60000;
  if (minutes == 0 && ms > 0) return l('<1 dk', '<1 min');
  return minutes >= 60
      ? l(
          '${minutes ~/ 60} sa ${minutes % 60} dk',
          '${minutes ~/ 60} h ${minutes % 60} min',
        )
      : l('$minutes dk', '$minutes min');
}

String clockLabel(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
