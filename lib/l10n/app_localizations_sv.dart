// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appTitle => 'BadPlan';

  @override
  String gameLevel(int level) {
    return 'Nivå $level';
  }

  @override
  String get gameExecutePlan => 'KÖR PLANEN!';

  @override
  String get gamePlanningPhase => 'Planera dina drag';

  @override
  String get gameExecutingPhase => 'Utför...';

  @override
  String gameMovesRemaining(int max, int remaining) {
    return 'Drag: $max ($remaining kvar)';
  }

  @override
  String get gameActionMoveUp => 'Upp';

  @override
  String get gameActionMoveDown => 'Ner';

  @override
  String get gameActionMoveLeft => 'Vänster';

  @override
  String get gameActionMoveRight => 'Höger';

  @override
  String get gameActionJump => 'Hoppa';

  @override
  String get gameActionWait => 'Vänta';

  @override
  String get gameActionPickup => 'Plocka upp';

  @override
  String gameGiftsCollected(int collected, int total) {
    return 'Presenter: $collected / $total';
  }

  @override
  String get gameVictoryTitle => 'Perfekt Plan!';

  @override
  String get gameVictoryMessage => 'Du nådde utgången!';

  @override
  String get gameNextLevel => 'Nästa Nivå';

  @override
  String get gameDefeatTitle => 'Dålig Plan!';

  @override
  String get gameDefeatObstacle => 'Ett hinder tog dig!';

  @override
  String get gameDefeatWater => 'Du ramlade i vattnet!';

  @override
  String get gameDefeatOutOfBounds => 'Du lämnade spelplanen!';

  @override
  String get gameRetry => 'Försök igen';

  @override
  String get gameClearPlan => 'Rensa';

  @override
  String get gameMaxStepsReached => 'Max antal drag nått';

  @override
  String get gameEmptyPlan => 'Lägg till minst ett drag innan start';
}
