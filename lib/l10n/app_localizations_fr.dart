// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'BadPlan';

  @override
  String gameLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String get gameExecutePlan => 'EXÉCUTER LE PLAN !';

  @override
  String get gamePlanningPhase => 'Planifiez vos actions';

  @override
  String get gameExecutingPhase => 'Exécution...';

  @override
  String gameMovesRemaining(int max, int remaining) {
    return 'Coups : $max ($remaining restants)';
  }

  @override
  String get gameActionMoveUp => 'Haut';

  @override
  String get gameActionMoveDown => 'Bas';

  @override
  String get gameActionMoveLeft => 'Gauche';

  @override
  String get gameActionMoveRight => 'Droite';

  @override
  String get gameActionJump => 'Sauter';

  @override
  String get gameActionWait => 'Attendre';

  @override
  String get gameActionPickup => 'Ramasser';

  @override
  String gameGiftsCollected(int collected, int total) {
    return 'Cadeaux : $collected / $total';
  }

  @override
  String get gameVictoryTitle => 'Plan Parfait !';

  @override
  String get gameVictoryMessage => 'Vous avez atteint la sortie avec succès.';

  @override
  String get gameNextLevel => 'Niveau Suivant';

  @override
  String get gameDefeatTitle => 'Mauvais Plan !';

  @override
  String get gameDefeatObstacle => 'Un obstacle vous a attrapé !';

  @override
  String get gameDefeatWater => 'Vous êtes tombé dans l\'eau !';

  @override
  String get gameDefeatOutOfBounds => 'Vous êtes sorti de la zone !';

  @override
  String get gameRetry => 'Réessayer';

  @override
  String get gameClearPlan => 'Effacer';

  @override
  String get gameMaxStepsReached => 'Limite de mouvements atteinte';

  @override
  String get gameEmptyPlan => 'Ajoutez au moins une action avant de lancer';
}
