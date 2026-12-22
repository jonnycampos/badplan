// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian (`no`).
class AppLocalizationsNo extends AppLocalizations {
  AppLocalizationsNo([String locale = 'no']) : super(locale);

  @override
  String get appTitle => 'BadPlan';

  @override
  String gameLevel(int level) {
    return 'Nivå $level';
  }

  @override
  String get gameExecutePlan => 'UTFØR PLAN!';

  @override
  String get gamePlanningPhase => 'Planlegg trekkene dine';

  @override
  String get gameExecutingPhase => 'Utfører...';

  @override
  String gameMovesRemaining(int max, int remaining) {
    return 'Trekk: $max ($remaining igjen)';
  }

  @override
  String get gameActionMoveUp => 'Opp';

  @override
  String get gameActionMoveDown => 'Ned';

  @override
  String get gameActionMoveLeft => 'Venstre';

  @override
  String get gameActionMoveRight => 'Høyre';

  @override
  String get gameActionJump => 'Hopp';

  @override
  String get gameActionWait => 'Vent';

  @override
  String get gameActionPickup => 'Plukk opp';

  @override
  String gameGiftsCollected(int collected, int total) {
    return 'Gaver: $collected / $total';
  }

  @override
  String get gameVictoryTitle => 'Perfekt Plan!';

  @override
  String get gameVictoryMessage => 'Du kom deg til utgangen!';

  @override
  String get gameNextLevel => 'Neste Nivå';

  @override
  String get gameDefeatTitle => 'Dårlig Plan!';

  @override
  String get gameDefeatObstacle => 'Et hinder tok deg!';

  @override
  String get gameDefeatWater => 'Du falt i vannet!';

  @override
  String get gameDefeatOutOfBounds => 'Du gikk ut av brettet!';

  @override
  String get gameRetry => 'Prøv igjen';

  @override
  String get gameClearPlan => 'Tøm';

  @override
  String get gameMaxStepsReached => 'Maks antall trekk nådd';

  @override
  String get gameEmptyPlan => 'Legg til minst ett trekk før start';
}
