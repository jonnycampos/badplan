// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'BadPlan';

  @override
  String gameLevel(int level) {
    return 'Level $level';
  }

  @override
  String get gameExecutePlan => 'PLAN UITVOEREN!';

  @override
  String get gamePlanningPhase => 'Plan je stappen';

  @override
  String get gameExecutingPhase => 'Uitvoeren...';

  @override
  String gameMovesRemaining(int max, int remaining) {
    return 'Zetten: $max ($remaining over)';
  }

  @override
  String get gameActionMoveUp => 'Omhoog';

  @override
  String get gameActionMoveDown => 'Omlaag';

  @override
  String get gameActionMoveLeft => 'Links';

  @override
  String get gameActionMoveRight => 'Rechts';

  @override
  String get gameActionJump => 'Springen';

  @override
  String get gameActionWait => 'Wachten';

  @override
  String get gameActionPickup => 'Pakken';

  @override
  String gameGiftsCollected(int collected, int total) {
    return 'Cadeaus: $collected / $total';
  }

  @override
  String get gameVictoryTitle => 'Perfect Plan!';

  @override
  String get gameVictoryMessage => 'Je hebt de uitgang met succes bereikt.';

  @override
  String get gameNextLevel => 'Volgend Level';

  @override
  String get gameDefeatTitle => 'Slecht Plan!';

  @override
  String get gameDefeatObstacle => 'Een obstakel heeft je gepakt!';

  @override
  String get gameDefeatWater => 'Je bent in het water gevallen!';

  @override
  String get gameDefeatOutOfBounds => 'Je bent van het veld gelopen!';

  @override
  String get gameRetry => 'Opnieuw';

  @override
  String get gameClearPlan => 'Wissen';

  @override
  String get gameMaxStepsReached => 'Maximaal aantal stappen bereikt';

  @override
  String get gameEmptyPlan => 'Voeg minimaal één actie toe';
}
