// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'BadPlan';

  @override
  String gameLevel(int level) {
    return 'Poziom $level';
  }

  @override
  String get gameExecutePlan => 'WYKONAJ PLAN!';

  @override
  String get gamePlanningPhase => 'Zaplanuj ruchy';

  @override
  String get gameExecutingPhase => 'Wykonywanie...';

  @override
  String gameMovesRemaining(int max, int remaining) {
    return 'Ruchy: $max (pozostało $remaining)';
  }

  @override
  String get gameActionMoveUp => 'Góra';

  @override
  String get gameActionMoveDown => 'Dół';

  @override
  String get gameActionMoveLeft => 'Lewo';

  @override
  String get gameActionMoveRight => 'Prawo';

  @override
  String get gameActionJump => 'Skok';

  @override
  String get gameActionWait => 'Czekaj';

  @override
  String get gameActionPickup => 'Zbierz';

  @override
  String gameGiftsCollected(int collected, int total) {
    return 'Prezenty: $collected / $total';
  }

  @override
  String get gameVictoryTitle => 'Genialny Plan!';

  @override
  String get gameVictoryMessage => 'Dotarłeś do wyjścia!';

  @override
  String get gameNextLevel => 'Następny Poziom';

  @override
  String get gameDefeatTitle => 'Zły Plan!';

  @override
  String get gameDefeatObstacle => 'Przeszkoda cię dopadła!';

  @override
  String get gameDefeatWater => 'Wpadłeś do wody!';

  @override
  String get gameDefeatOutOfBounds => 'Wypadłeś z planszy!';

  @override
  String get gameRetry => 'Spróbuj ponownie';

  @override
  String get gameClearPlan => 'Wyczyść';

  @override
  String get gameMaxStepsReached => 'Osiągnięto limit ruchów';

  @override
  String get gameEmptyPlan => 'Dodaj przynajmniej jeden ruch';
}
