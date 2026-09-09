import '../l10n/language.dart';
import '../domain/focus_state.dart';
import 'catalog.dart';

String returnHomeMessage(FocusState state) {
  // _prepare advances the destination; history keeps the actual finished trip.
  final completed = state.history.where((record) => record.completed);
  final place = completed.isEmpty
      ? 'Keşif'
      : '${katalog[completed.first.destination - 1].isim} keşfi';
  final minutes = state.sessionDurationMs ~/ 60000;
  final englishPlace = completed.isEmpty
      ? 'Your exploration'
      : 'Your exploration of ${katalog[completed.first.destination - 1].isim}';
  return l(
    '$place tamamlandı. Dünya’ya hoş geldin!\nEvinde $minutes dakikalık dinlenme zamanı.',
    '$englishPlace is complete. Welcome back to Earth!\nEnjoy $minutes minutes of rest at home.',
  );
}

const _homeMessages = [
  'Uzak bir dünyaya bir adım daha attın. Şimdi omuzlarını gevşet; evdesin.',
  'Her odaklanma yeni bir ufuk açar. Mavi gezegeninde biraz nefeslen.',
  'Keşif defterine yeni bir sayfa ekledin. Gözlerini ekrandan ayır, evinin seslerini dinle.',
  'En cesur kâşifler de dinlenir. Bir bardak su iç; sonraki yolculuk seni bekler.',
  'Bugün evrenin biraz daha büyüdü. Ayağa kalk, Dünya’nın üzerinde birkaç adım at.',
  'Küçük adımların seni uzaklara taşıyor. Şimdi pencerenden kendi gezegenine bak.',
  'Rotanda ilerledin; acele etmene gerek yok. Evinde kendine sakin bir an ayır.',
  'Bir keşif daha hatırana katıldı. Ellerini dinlendir, nefesine kulak ver.',
  'Yıldızlara uzanırken kendini unutma. Dünya’da sana ait bir dinlenme anı var.',
  'Yeni ufuklara emek vererek ulaştın. Şimdi gözlerini dinlendir; yolculuk bekleyebilir.',
  'Her dönüş, yeniden başlamak için bir fırsat. Mavi evinde enerjini topla.',
  'Keşfettiğin yollar geride kalmadı; seninle büyüyor. Bu molayı kendine ayır.',
];

String breakMotivation(FocusState state) {
  // Stable through ticks, pauses and relaunches; advances with each new break.
  final index = (state.completedFocus - 1).clamp(0, 10000000);
  return l(
    _homeMessages[index % _homeMessages.length],
    _englishHomeMessages[index % _englishHomeMessages.length],
  );
}

const _englishHomeMessages = [
  "You took another step toward a distant world. Relax your shoulders; you are home.",
  "Every moment of focus opens a new horizon. Take a breath on your blue planet.",
  "You added a page to your exploration journal. Look away from the screen and listen to the sounds of home.",
  "Even the bravest explorers rest. Have a glass of water; the next journey can wait.",
  "Your universe grew a little today. Stand up and take a few steps on Earth.",
  "Your small steps carry you far. Look out of the window at your own planet.",
  "You moved along your route; there is no need to rush. Give yourself a quiet moment at home.",
  "Another exploration has joined your memories. Rest your hands and listen to your breathing.",
  "As you reach for the stars, remember yourself. A moment of rest on Earth is yours.",
  "You reached new horizons through effort. Rest your eyes now; the journey can wait.",
  "Every return is a chance to begin again. Recharge in your blue home.",
  "The paths you explored are growing with you. Let this break be yours.",
];
