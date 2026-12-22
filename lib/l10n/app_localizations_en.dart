// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'BadPlan';

  @override
  String gameLevel(int level) {
    return 'Level $level';
  }

  @override
  String get gameExecutePlan => 'EXECUTE PLAN!';

  @override
  String get gamePlanningPhase => 'Plan your moves';

  @override
  String get gameExecutingPhase => 'Executing...';

  @override
  String gameMovesRemaining(int max, int remaining) {
    return 'Moves: $max ($remaining left)';
  }

  @override
  String get gameActionMoveUp => 'Up';

  @override
  String get gameActionMoveDown => 'Down';

  @override
  String get gameActionMoveLeft => 'Left';

  @override
  String get gameActionMoveRight => 'Right';

  @override
  String get gameActionJump => 'Jump';

  @override
  String get gameActionWait => 'Wait';

  @override
  String get gameActionPickup => 'Pickup';

  @override
  String gameGiftsCollected(int collected, int total) {
    return 'Gifts: $collected / $total';
  }

  @override
  String get gameVictoryTitle => 'Perfect Plan!';

  @override
  String get gameVictoryMessage => 'You reached the exit successfully.';

  @override
  String get gameNextLevel => 'Next Level';

  @override
  String get gameDefeatTitle => 'Bad Plan!';

  @override
  String get gameDefeatObstacle => 'An obstacle caught you!';

  @override
  String get gameDefeatWater => 'You fell into the water!';

  @override
  String get gameDefeatOutOfBounds => 'You went out of bounds!';

  @override
  String get gameRetry => 'Retry';

  @override
  String get gameClearPlan => 'Clear';

  @override
  String get gameMaxStepsReached => 'Max steps limit reached';

  @override
  String get gameEmptyPlan => 'Add at least one move before starting';
}
