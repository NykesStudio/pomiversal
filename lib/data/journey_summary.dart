import '../l10n/language.dart';
import '../domain/focus_state.dart';

String journeySummary(FocusState state, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final monday = DateTime(
    today.year,
    today.month,
    today.day - today.weekday + 1,
  );
  var trips = 0, totalMs = 0, activeDays = 0;
  for (var i = 0; i < today.weekday; i++) {
    final key = dayKey(DateTime(monday.year, monday.month, monday.day + i));
    trips += state.dailySessions[key] ?? 0;
    final ms = state.dailyMs[key] ?? 0;
    totalMs += ms;
    if (ms > 0) activeDays++;
  }
  final minutes = totalMs ~/ 60000;
  if (trips == 0 && activeDays == 0) {
    return l(
      'Bu haftanın gökyüzü henüz boş. İlk yolculuğun için Dünya seni bekliyor.',
      'This week’s sky is still open. Earth awaits your first journey.',
    );
  }
  if (trips == 0) {
    return l(
      'Bu hafta kendine $minutes dakika ayırdın. İlk keşfin adım adım yaklaşıyor.',
      'You gave yourself $minutes minutes this week. Your first discovery is getting closer, step by step.',
    );
  }
  return l(
    'Bu hafta $trips keşfi tamamlayıp Dünya’ya döndün.\n$activeDays farklı günde, kendine $minutes dakika ayırdın.',
    'This week you completed $trips explorations and returned to Earth.\nYou gave yourself $minutes minutes across $activeDays days.',
  );
}
