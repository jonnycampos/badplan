// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'BadPlan';

  @override
  String gameLevel(int level) {
    return 'Livello $level';
  }

  @override
  String get gameExecutePlan => 'ESEGUI PIANO!';

  @override
  String get gamePlanningPhase => 'Pianifica le tue mosse';

  @override
  String get gameExecutingPhase => 'Esecuzione...';

  @override
  String gameMovesRemaining(int max, int remaining) {
    return 'Mosse: $max ($remaining rimaste)';
  }

  @override
  String get gameActionMoveUp => 'Su';

  @override
  String get gameActionMoveDown => 'Giù';

  @override
  String get gameActionMoveLeft => 'Sinistra';

  @override
  String get gameActionMoveRight => 'Destra';

  @override
  String get gameActionJump => 'Salta';

  @override
  String get gameActionWait => 'Aspetta';

  @override
  String get gameActionPickup => 'Raccogli';

  @override
  String gameGiftsCollected(int collected, int total) {
    return 'Regali: $collected / $total';
  }

  @override
  String get gameVictoryTitle => 'Piano Perfetto!';

  @override
  String get gameVictoryMessage => 'Hai raggiunto l\'uscita con successo.';

  @override
  String get gameNextLevel => 'Prossimo Livello';

  @override
  String get gameDefeatTitle => 'Cattivo Piano!';

  @override
  String get gameDefeatObstacle => 'Un ostacolo ti ha preso!';

  @override
  String get gameDefeatWater => 'Sei caduto in acqua!';

  @override
  String get gameDefeatOutOfBounds => 'Sei uscito dal campo!';

  @override
  String get gameRetry => 'Riprova';

  @override
  String get gameClearPlan => 'Cancella';

  @override
  String get gameMaxStepsReached => 'Limite mosse raggiunto';

  @override
  String get gameEmptyPlan => 'Aggiungi almeno una mossa prima di iniziare';
}
