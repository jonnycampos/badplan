// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'BadPlan';

  @override
  String gameLevel(int level) {
    return 'Level $level';
  }

  @override
  String get gameExecutePlan => 'PLAN AUSFÜHREN!';

  @override
  String get gamePlanningPhase => 'Plane deine Schritte';

  @override
  String get gameExecutingPhase => 'Ausführen...';

  @override
  String gameMovesRemaining(int max, int remaining) {
    return 'Züge: $max ($remaining übrig)';
  }

  @override
  String get gameActionMoveUp => 'Hoch';

  @override
  String get gameActionMoveDown => 'Runter';

  @override
  String get gameActionMoveLeft => 'Links';

  @override
  String get gameActionMoveRight => 'Rechts';

  @override
  String get gameActionJump => 'Springen';

  @override
  String get gameActionWait => 'Warten';

  @override
  String get gameActionPickup => 'Aufheben';

  @override
  String gameGiftsCollected(int collected, int total) {
    return 'Geschenke: $collected / $total';
  }

  @override
  String get gameVictoryTitle => 'Perfekter Plan!';

  @override
  String get gameVictoryMessage => 'Du hast das Ziel erfolgreich erreicht.';

  @override
  String get gameNextLevel => 'Nächstes Level';

  @override
  String get gameDefeatTitle => 'Schlechter Plan!';

  @override
  String get gameDefeatObstacle => 'Ein Hindernis hat dich erwischt!';

  @override
  String get gameDefeatWater => 'Du bist ins Wasser gefallen!';

  @override
  String get gameDefeatOutOfBounds => 'Du hast das Spielfeld verlassen!';

  @override
  String get gameRetry => 'Wiederholen';

  @override
  String get gameClearPlan => 'Löschen';

  @override
  String get gameMaxStepsReached => 'Maximale Schrittzahl erreicht';

  @override
  String get gameEmptyPlan => 'Füge mindestens eine Aktion hinzu';
}
