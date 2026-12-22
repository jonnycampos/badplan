// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get appTitle => 'BadPlan';

  @override
  String gameLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String get gameExecutePlan => 'UDFØR PLAN!';

  @override
  String get gamePlanningPhase => 'Planlæg dine træk';

  @override
  String get gameExecutingPhase => 'Udfører...';

  @override
  String gameMovesRemaining(int max, int remaining) {
    return 'Træk: $max ($remaining tilbage)';
  }

  @override
  String get gameActionMoveUp => 'Op';

  @override
  String get gameActionMoveDown => 'Ned';

  @override
  String get gameActionMoveLeft => 'Venstre';

  @override
  String get gameActionMoveRight => 'Højre';

  @override
  String get gameActionJump => 'Hop';

  @override
  String get gameActionWait => 'Vent';

  @override
  String get gameActionPickup => 'Saml op';

  @override
  String gameGiftsCollected(int collected, int total) {
    return 'Gaver: $collected / $total';
  }

  @override
  String get gameVictoryTitle => 'Perfekt Plan!';

  @override
  String get gameVictoryMessage => 'Du nåede udgangen!';

  @override
  String get gameNextLevel => 'Næste Niveau';

  @override
  String get gameDefeatTitle => 'Dårlig Plan!';

  @override
  String get gameDefeatObstacle => 'En forhindring fangede dig!';

  @override
  String get gameDefeatWater => 'Du faldt i vandet!';

  @override
  String get gameDefeatOutOfBounds => 'Du røg ud af banen!';

  @override
  String get gameRetry => 'Prøv igen';

  @override
  String get gameClearPlan => 'Ryd';

  @override
  String get gameMaxStepsReached => 'Maksimum antal træk nået';

  @override
  String get gameEmptyPlan => 'Tilføj mindst ét træk før start';
}
