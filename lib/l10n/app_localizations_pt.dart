// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'BadPlan';

  @override
  String gameLevel(int level) {
    return 'Nível $level';
  }

  @override
  String get gameExecutePlan => 'EXECUTAR PLANO!';

  @override
  String get gamePlanningPhase => 'Planeia os teus passos';

  @override
  String get gameExecutingPhase => 'A executar...';

  @override
  String gameMovesRemaining(int max, int remaining) {
    return 'Movimentos: $max ($remaining restantes)';
  }

  @override
  String get gameActionMoveUp => 'Cima';

  @override
  String get gameActionMoveDown => 'Baixo';

  @override
  String get gameActionMoveLeft => 'Esquerda';

  @override
  String get gameActionMoveRight => 'Direita';

  @override
  String get gameActionJump => 'Saltar';

  @override
  String get gameActionWait => 'Esperar';

  @override
  String get gameActionPickup => 'Apanhar';

  @override
  String gameGiftsCollected(int collected, int total) {
    return 'Presentes: $collected / $total';
  }

  @override
  String get gameVictoryTitle => 'Plano Perfeito!';

  @override
  String get gameVictoryMessage => 'Alcançaste a saída com sucesso.';

  @override
  String get gameNextLevel => 'Próximo Nível';

  @override
  String get gameDefeatTitle => 'Mau Plano!';

  @override
  String get gameDefeatObstacle => 'Um obstáculo apanhou-te!';

  @override
  String get gameDefeatWater => 'Caíste na água!';

  @override
  String get gameDefeatOutOfBounds => 'Saíste do mapa!';

  @override
  String get gameRetry => 'Tentar novamente';

  @override
  String get gameClearPlan => 'Limpar';

  @override
  String get gameMaxStepsReached => 'Limite de passos atingido';

  @override
  String get gameEmptyPlan => 'Adiciona pelo menos uma ação antes de começar';
}
