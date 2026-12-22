import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/game_models.dart';
import '../models/level_definition.dart';
import '../models/level_template.dart';

/// Un sub-tramo de movimiento de un obstáculo móvil (con teletransporte opcional si pisa un portal).
class ObstacleStepSegment {
  final (int x, int y) from;
  final (int x, int y) to;
  final (int x, int y)? teleportTo;
  final Direction direction;

  const ObstacleStepSegment({
    required this.from,
    required this.to,
    this.teleportTo,
    required this.direction,
  });

  (int x, int y) get finalPos => teleportTo ?? to;
}

/// Trayectoria de un obstáculo móvil durante un turno (1 tramo para x1, 2 tramos para x2).
class ObstacleStepTrack {
  final String id;
  final String emoji;
  final String? spriteAsset;
  final int speed;
  final List<ObstacleStepSegment> segments;

  const ObstacleStepTrack({
    required this.id,
    required this.emoji,
    required this.spriteAsset,
    required this.speed,
    required this.segments,
  });

  (int x, int y) get startPos => segments.first.from;
  (int x, int y) get finalPos => segments.last.finalPos;
}

/// Estado de interpolación de un turno dentro de una reproducción continua del plan.
class TurnAnimationState {
  final int stepIndex;
  final (int x, int y) playerFrom;
  final (int x, int y) playerTo;
  final (int x, int y)? playerTeleportTo;
  final Direction playerDirection;
  final bool playerMoved;
  final bool playerJumped;
  final List<ObstacleStepTrack> obstacleTracks;
  final DefeatReason? midpointDefeat;
  final List<int> collectedGiftIndices;

  const TurnAnimationState({
    required this.stepIndex,
    required this.playerFrom,
    required this.playerTo,
    this.playerTeleportTo,
    required this.playerDirection,
    required this.playerMoved,
    required this.playerJumped,
    required this.obstacleTracks,
    this.midpointDefeat,
    this.collectedGiftIndices = const [],
  });

  (int x, int y) get playerFinalPos => playerTeleportTo ?? playerTo;
}

/// Reproducción completa precalculada de todo el plan para animarse en un solo recorrido
/// continuo a 60 fps sin micro-pausas entre casillas.
class PlanPlayback {
  final int token;
  final List<TurnAnimationState> turns;
  final double totalUnits;
  final GamePlayStatus finalStatus;
  final DefeatReason? finalDefeatReason;

  const PlanPlayback({
    required this.token,
    required this.turns,
    required this.totalUnits,
    required this.finalStatus,
    this.finalDefeatReason,
  });
}

class GameViewModel extends ChangeNotifier {
  final List<LevelDefinition> _allLevels = GameLevels.getLevels();
  int _currentLevelIndex = 0;

  // Estado del juego
  GamePlayStatus _status = GamePlayStatus.planning;
  DefeatReason? _defeatReason;

  // Duración de un turno (1 casilla del personaje / 2 casillas de zombie_thin)
  static const Duration stepDuration = Duration(milliseconds: 620);

  // Posición y estado visual del jugador
  int _playerX = 0;
  int _playerY = 0;
  Direction _playerDirection = Direction.up;

  // Plan programado por el usuario
  final List<ActionType> _plannedActions = [];

  // Notificadores granulares para evitar reconstruir toda la pantalla durante los 60fps
  final ValueNotifier<int> executingStepNotifier = ValueNotifier<int>(-1);
  final ValueNotifier<int> collectedGiftsNotifier = ValueNotifier<int>(0);

  // Reproducción continua del plan actual (controlada a 60fps por un único AnimationController)
  PlanPlayback? _activePlayback;
  int _playbackTokenCounter = 0;

  // Entidades activas clonadas para la partida
  late List<MovingObstacle> _currentObstacles;
  late List<GiftItem> _currentGifts;
  late Map<(int x, int y), StaticObstacle> _currentStaticObstacles;

  GameViewModel() {
    _loadLevel(_currentLevelIndex);
    _loadAssetLevels();
  }

  Future<void> _loadAssetLevels() async {
    bool anyLoaded = false;
    for (int i = 0; i < GameLevels.assetPaths.length; i++) {
      final path = GameLevels.assetPaths[i];
      try {
        final level = await LevelDefinition.fromAsset(path);
        if (i < _allLevels.length) {
          _allLevels[i] = level;
        } else {
          _allLevels.add(level);
        }
        anyLoaded = true;
      } catch (e) {
        debugPrint('Could not load $path from assets: $e');
      }
    }
    if (anyLoaded) {
      _loadLevel(_currentLevelIndex);
    }
  }

  /// Permite cargar un nivel en tiempo de ejecución desde un String JSON
  void loadLevelFromJsonString(String jsonString) {
    try {
      final data = json.decode(jsonString) as Map<String, dynamic>;
      final level = LevelDefinition.fromJson(data);
      if (_currentLevelIndex < _allLevels.length) {
        _allLevels[_currentLevelIndex] = level;
      } else {
        _allLevels.add(level);
      }
      _loadLevel(_currentLevelIndex);
    } catch (e) {
      debugPrint('Error parsing level JSON: $e');
    }
  }

  // Getters
  GamePlayStatus get status => _status;
  DefeatReason? get defeatReason => _defeatReason;
  int get currentLevelNumber => _allLevels[_currentLevelIndex].levelNumber;
  String get currentTheme => _allLevels[_currentLevelIndex].theme;
  LevelTemplate get currentTemplate => _allLevels[_currentLevelIndex].template;
  int get gridSize => _allLevels[_currentLevelIndex].gridSize;
  int get cols => _allLevels[_currentLevelIndex].cols;
  int get rows => _allLevels[_currentLevelIndex].rows;
  int get maxSteps => _allLevels[_currentLevelIndex].maxSteps;
  int get playerX => _playerX;
  int get playerY => _playerY;
  Direction get playerDirection => _playerDirection;
  PlanPlayback? get activePlayback => _activePlayback;
  List<ActionType> get plannedActions => List.unmodifiable(_plannedActions);
  int get currentExecutingStepIndex => executingStepNotifier.value;
  List<MovingObstacle> get obstacles => _currentObstacles;
  List<GiftItem> get gifts => _currentGifts;
  Map<(int x, int y), StaticObstacle> get staticObstacles => _currentStaticObstacles;
  Map<(int x, int y), PortalTile> get portals => _allLevels[_currentLevelIndex].portals;
  (int x, int y) get exitPos => _allLevels[_currentLevelIndex].exitPos;
  int get collectedGiftsCount => collectedGiftsNotifier.value;
  int get totalGiftsCount => _allLevels[_currentLevelIndex].gifts.length;

  /// Carga un nivel reseteando entidades a su estado inicial
  void _loadLevel(int index) {
    final level = _allLevels[index];
    _playerX = level.startPos.$1;
    _playerY = level.startPos.$2;
    _playerDirection = Direction.up;
    _activePlayback = null;
    _currentStaticObstacles = Map.from(level.staticObstacles);
    _currentObstacles = level.obstacles.map((o) => o.copy()).toList();
    _currentGifts = level.gifts.map((g) => g.copy()).toList();
    collectedGiftsNotifier.value = 0;
    _status = GamePlayStatus.planning;
    _defeatReason = null;
    executingStepNotifier.value = -1;
    notifyListeners();
  }

  /// Añade una acción al plan
  void addAction(ActionType action) {
    if (_status != GamePlayStatus.planning) return;
    if (_plannedActions.length >= maxSteps) return;
    _plannedActions.add(action);
    notifyListeners();
  }

  /// Quita una acción del plan
  void removeActionAt(int index) {
    if (_status != GamePlayStatus.planning) return;
    if (index >= 0 && index < _plannedActions.length) {
      _plannedActions.removeAt(index);
      notifyListeners();
    }
  }

  /// Limpia todo el plan
  void clearPlan() {
    if (_status != GamePlayStatus.planning) return;
    _plannedActions.clear();
    notifyListeners();
  }

  /// Reintenta el nivel limpiando la lista de movimientos para empezar de cero
  void retryLevel() {
    _plannedActions.clear();
    _loadLevel(_currentLevelIndex);
  }

  /// Avanza al siguiente nivel disponible
  void nextLevel() {
    _plannedActions.clear();
    if (_currentLevelIndex + 1 < _allLevels.length) {
      _currentLevelIndex++;
    } else {
      _currentLevelIndex = 0; // Vuelve al inicio tras ganar todo
    }
    _loadLevel(_currentLevelIndex);
  }

  /// Precalcula todo el plan de golpe para que el tablero lo anime en una sola
  /// animación continua a 60 fps sin micro-pausas al llegar al centro de cada casilla.
  void executePlan() {
    if (_status != GamePlayStatus.planning || _plannedActions.isEmpty) return;

    final blockedCells = _currentStaticObstacles.keys.toSet();
    final levelPortals = portals;
    final simulatedGifts = _currentGifts.map((g) => g.copy()).toList();
    final turns = <TurnAnimationState>[];

    GamePlayStatus finalStatus = GamePlayStatus.victory;
    DefeatReason? finalDefeatReason;
    double totalUnits = 0.0;

    for (int stepIndex = 0; stepIndex < _plannedActions.length; stepIndex++) {
      final prevPlayerPos = (_playerX, _playerY);
      final action = _plannedActions[stepIndex];
      final didMove = _processPlayerAction(action);
      final steppedPlayerPos = (_playerX, _playerY);

      // Teletransporte automático del jugador si entró en un portal desde otra casilla
      (int, int)? playerTeleportTo;
      if (didMove) {
        final portal = levelPortals[steppedPlayerPos];
        if (portal != null) {
          playerTeleportTo = portal.linkedPos;
          _playerX = portal.linkedPos.$1;
          _playerY = portal.linkedPos.$2;
        }
      }

      final tracks = <ObstacleStepTrack>[];
      DefeatReason? midpointDefeat;

      for (final obs in _currentObstacles) {
        final segments = <ObstacleStepSegment>[];
        final subSteps = obs.speed < 1 ? 1 : obs.speed;

        for (int s = 0; s < subSteps; s++) {
          final beforePos = (obs.x, obs.y);
          obs.stepSingle(cols: cols, rows: rows, blockedCells: blockedCells);
          final steppedObsPos = (obs.x, obs.y);

          (int, int)? obsTeleportTo;
          if (steppedObsPos != beforePos) {
            final portal = levelPortals[steppedObsPos];
            if (portal != null) {
              obsTeleportTo = portal.linkedPos;
              obs.x = portal.linkedPos.$1;
              obs.y = portal.linkedPos.$2;
            }
          }

          segments.add(
            ObstacleStepSegment(
              from: beforePos,
              to: steppedObsPos,
              teleportTo: obsTeleportTo,
              direction: obs.direction,
            ),
          );

          if (s == 0 && subSteps >= 2 && midpointDefeat == null) {
            final obsAfterSubStep = (obs.x, obs.y);
            final hitAtMidpoint =
                (!didMove &&
                    obsAfterSubStep.$1 == steppedPlayerPos.$1 &&
                    obsAfterSubStep.$2 == steppedPlayerPos.$2) ||
                (steppedObsPos == prevPlayerPos && beforePos == steppedPlayerPos);
            if (hitAtMidpoint) {
              midpointDefeat = DefeatReason.hitObstacle;
            }
          }
        }

        tracks.add(
          ObstacleStepTrack(
            id: obs.id,
            emoji: obs.emoji,
            spriteAsset: obs.spriteAsset,
            speed: obs.speed,
            segments: segments,
          ),
        );
      }

      if (midpointDefeat != null) {
        turns.add(
          TurnAnimationState(
            stepIndex: stepIndex,
            playerFrom: prevPlayerPos,
            playerTo: steppedPlayerPos,
            playerTeleportTo: playerTeleportTo,
            playerDirection: _playerDirection,
            playerMoved: didMove,
            playerJumped: action == ActionType.jump,
            obstacleTracks: tracks,
            midpointDefeat: midpointDefeat,
          ),
        );
        totalUnits = stepIndex + 0.5;
        finalStatus = GamePlayStatus.defeat;
        finalDefeatReason = midpointDefeat;
        break;
      }

      final stepTurn = TurnAnimationState(
        stepIndex: stepIndex,
        playerFrom: prevPlayerPos,
        playerTo: steppedPlayerPos,
        playerTeleportTo: playerTeleportTo,
        playerDirection: _playerDirection,
        playerMoved: didMove,
        playerJumped: action == ActionType.jump,
        obstacleTracks: tracks,
      );

      // Comprobar colisiones al final de este paso
      DefeatReason? stepDefeat;
      if (_checkOutOfBounds()) {
        stepDefeat = DefeatReason.outOfBounds;
      } else {
        final hazardDefeat = _checkStaticObstacleDefeat();
        if (hazardDefeat != null) {
          stepDefeat = hazardDefeat;
        } else if (_checkObstacleCollisions(stepTurn)) {
          stepDefeat = DefeatReason.hitObstacle;
        }
      }

      if (stepDefeat != null) {
        turns.add(stepTurn);
        totalUnits = (stepIndex + 1).toDouble();
        finalStatus = GamePlayStatus.defeat;
        finalDefeatReason = stepDefeat;
        break;
      }

      // Solo se recogen regalos/artículos si el jugador usa explícitamente el botón Recoger
      final pickedIndices = <int>[];
      if (action == ActionType.pickup) {
        for (int i = 0; i < simulatedGifts.length; i++) {
          final gift = simulatedGifts[i];
          if (!gift.isCollected && gift.x == _playerX && gift.y == _playerY) {
            gift.isCollected = true;
            pickedIndices.add(i);
          }
        }
      }

      turns.add(
        TurnAnimationState(
          stepIndex: stepIndex,
          playerFrom: prevPlayerPos,
          playerTo: steppedPlayerPos,
          playerTeleportTo: playerTeleportTo,
          playerDirection: _playerDirection,
          playerMoved: didMove,
          playerJumped: action == ActionType.jump,
          obstacleTracks: tracks,
          collectedGiftIndices: pickedIndices,
        ),
      );
      totalUnits = (stepIndex + 1).toDouble();
    }

    // Si sobrevivió a todos los pasos, comprobar si terminó en la salida
    if (finalDefeatReason == null) {
      final level = _allLevels[_currentLevelIndex];
      if (_playerX == level.exitPos.$1 && _playerY == level.exitPos.$2) {
        finalStatus = GamePlayStatus.victory;
      } else {
        finalStatus = GamePlayStatus.defeat;
        finalDefeatReason = DefeatReason.outOfBounds;
      }
    }

    _playbackTokenCounter++;
    _activePlayback = PlanPlayback(
      token: _playbackTokenCounter,
      turns: turns,
      totalUnits: totalUnits,
      finalStatus: finalStatus,
      finalDefeatReason: finalDefeatReason,
    );
    if (turns.isNotEmpty) {
      _applyCollectedGifts(turns.first.collectedGiftIndices);
    }
    executingStepNotifier.value = 0;
    _status = GamePlayStatus.executing;
    notifyListeners();
  }

  /// Actualiza el paso resaltado y los regalos recogidos durante la reproducción continua
  /// usando `ValueNotifier` (sin llamar a `notifyListeners()` para evitar rebuilds del tablero).
  void onPlaybackStepEntered(int stepIndex) {
    final playback = _activePlayback;
    if (_status != GamePlayStatus.executing || playback == null) return;
    if (stepIndex == executingStepNotifier.value) return;

    // Aplicar regalos recogidos hasta el paso actual inclusive (para que desaparezcan al instante)
    for (int i = 0; i <= stepIndex && i < playback.turns.length; i++) {
      _applyCollectedGifts(playback.turns[i].collectedGiftIndices);
    }

    executingStepNotifier.value = stepIndex;
  }

  /// Llamado al terminar por completo la animación continua del plan.
  void onPlaybackCompleted() {
    final playback = _activePlayback;
    if (_status != GamePlayStatus.executing || playback == null) return;

    for (final turn in playback.turns) {
      _applyCollectedGifts(turn.collectedGiftIndices);
    }

    _activePlayback = null;
    if (playback.finalStatus == GamePlayStatus.victory) {
      _status = GamePlayStatus.victory;
      notifyListeners();
    } else {
      _triggerDefeat(playback.finalDefeatReason ?? DefeatReason.outOfBounds);
    }
  }

  void _applyCollectedGifts(List<int> indices) {
    int newlyCollected = 0;
    for (final idx in indices) {
      if (idx >= 0 && idx < _currentGifts.length && !_currentGifts[idx].isCollected) {
        _currentGifts[idx].isCollected = true;
        newlyCollected++;
      }
    }
    if (newlyCollected > 0) {
      collectedGiftsNotifier.value += newlyCollected;
    }
  }

  @override
  void dispose() {
    executingStepNotifier.dispose();
    collectedGiftsNotifier.dispose();
    super.dispose();
  }

  /// Actualiza la posición y orientación del jugador. Devuelve `true` si hubo desplazamiento.
  bool _processPlayerAction(ActionType action) {
    switch (action) {
      case ActionType.moveUp:
        _playerY--;
        _playerDirection = Direction.up;
        return true;
      case ActionType.moveDown:
        _playerY++;
        _playerDirection = Direction.down;
        return true;
      case ActionType.moveLeft:
        _playerX--;
        _playerDirection = Direction.left;
        return true;
      case ActionType.moveRight:
        _playerX++;
        _playerDirection = Direction.right;
        return true;
      case ActionType.jump:
        // Salto de 2 casillas en la orientación actual
        switch (_playerDirection) {
          case Direction.up:
            _playerY -= 2;
            break;
          case Direction.down:
            _playerY += 2;
            break;
          case Direction.left:
            _playerX -= 2;
            break;
          case Direction.right:
            _playerX += 2;
            break;
        }
        return true;
      case ActionType.wait:
      case ActionType.pickup:
        // No se mueve de casilla
        return false;
    }
  }

  bool _checkOutOfBounds() {
    return _playerX < 0 || _playerX >= cols || _playerY < 0 || _playerY >= rows;
  }

  DefeatReason? _checkStaticObstacleDefeat() {
    final staticObstacle = _currentStaticObstacles[(_playerX, _playerY)];
    if (staticObstacle != null) {
      return currentTemplate.defeatReasonFor(staticObstacle.type);
    }
    return null;
  }

  bool _checkObstacleCollisions(TurnAnimationState turn) {
    final currentPlayerPos = turn.playerFinalPos;
    final prevPlayerPos = turn.playerFrom;
    final steppedPlayerPos = turn.playerTo;
    for (final track in turn.obstacleTracks) {
      if (track.segments.isEmpty) continue;
      if (track.finalPos == currentPlayerPos) {
        return true;
      }
      // Cruce frontal (el jugador y el enemigo intercambiaron casillas al caminar)
      if (track.segments.last.to == prevPlayerPos &&
          track.startPos == steppedPlayerPos) {
        return true;
      }
    }
    return false;
  }

  void _triggerDefeat(DefeatReason reason) {
    _activePlayback = null;
    _status = GamePlayStatus.defeat;
    _defeatReason = reason;
    notifyListeners();
  }
}
