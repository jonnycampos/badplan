// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'BadPlan';

  @override
  String gameLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String get gameExecutePlan => '¡EJECUTAR PLAN!';

  @override
  String get gamePlanningPhase => 'Planifica tus pasos';

  @override
  String get gameExecutingPhase => 'Ejecutando...';

  @override
  String gameMovesRemaining(int max, int remaining) {
    return 'Movimientos: $max ($remaining restantes)';
  }

  @override
  String get gameActionMoveUp => 'Arriba';

  @override
  String get gameActionMoveDown => 'Abajo';

  @override
  String get gameActionMoveLeft => 'Izquierda';

  @override
  String get gameActionMoveRight => 'Derecha';

  @override
  String get gameActionJump => 'Saltar';

  @override
  String get gameActionWait => 'Esperar';

  @override
  String get gameActionPickup => 'Recoger';

  @override
  String gameGiftsCollected(int collected, int total) {
    return 'Regalos: $collected / $total';
  }

  @override
  String get gameVictoryTitle => '¡Plan Perfecto!';

  @override
  String get gameVictoryMessage => 'Has llegado a la meta con éxito.';

  @override
  String get gameNextLevel => 'Siguiente Nivel';

  @override
  String get gameDefeatTitle => '¡Mal Plan!';

  @override
  String get gameDefeatObstacle => '¡Te ha atrapado un obstáculo!';

  @override
  String get gameDefeatWater => '¡Has caído al agua!';

  @override
  String get gameDefeatOutOfBounds => '¡Te has salido del mapa!';

  @override
  String get gameRetry => 'Reintentar';

  @override
  String get gameClearPlan => 'Limpiar';

  @override
  String get gameMaxStepsReached => 'Límite de pasos alcanzado';

  @override
  String get gameEmptyPlan => 'Añade al menos una acción antes de empezar';
}
