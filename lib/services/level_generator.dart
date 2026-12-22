import 'dart:collection';
import 'dart:math';
import '../models/game_models.dart';
import '../models/level_definition.dart';
import '../models/level_template.dart';

/// Generador procedural de niveles basado en plantillas (`land`, `sea`, etc.)
/// con soporte para áreas conectadas (`floor_water_*`), obstáculos estáticos
/// y validación de camino resolvible mediante BFS.
class LevelGenerator {
  final Random _random;

  LevelGenerator({int? seed}) : _random = Random(seed);

  /// Genera un [LevelDefinition] válido y exportable a JSON con `.toJson()` / `.toJsonString()`.
  LevelDefinition generate({
    required int levelNumber,
    String templateId = 'land',
    String? id,
    int cols = 5,
    int rows = 5,
    int staticObstacleCount = 3,
    int connectedAreaCount = 1,
    int minConnectedLength = 2,
    int maxConnectedLength = 3,
    int collectibleCount = 2,
  }) {
    final template = LevelTemplates.resolve(templateId);
    final startPos = (_random.nextInt(cols), rows - 1);
    final exitPos = (_random.nextInt(cols), 0);

    final blocked = <(int, int)>{};
    final connectedAreas = <ConnectedArea>[];
    final staticObstacles = <(int, int), StaticObstacle>{};

    // 1. Generar áreas conectadas (ej: tramos rectos de water) si la plantilla las soporta
    final connectedTypes = template.connectedObstacleTypes;
    if (connectedTypes.isNotEmpty && connectedAreaCount > 0) {
      for (int i = 0; i < connectedAreaCount; i++) {
        final type = connectedTypes[_random.nextInt(connectedTypes.length)];
        final area = _tryPlaceConnectedArea(
          type: type,
          cols: cols,
          rows: rows,
          startPos: startPos,
          exitPos: exitPos,
          blocked: blocked,
          existingAreas: connectedAreas,
          minLength: minConnectedLength,
          maxLength: maxConnectedLength,
        );
        if (area != null) {
          connectedAreas.add(area);
          blocked.addAll(area.cells);
        }
      }
    }

    // 2. Colocar obstáculos estáticos individuales (ej: fence, roca, reef, red)
    final obstacleTypes = template.staticObstacleTypes;
    if (obstacleTypes.isNotEmpty && staticObstacleCount > 0) {
      int attempts = 0;
      int placed = 0;
      while (placed < staticObstacleCount && attempts < staticObstacleCount * 15) {
        attempts++;
        final x = _random.nextInt(cols);
        final y = _random.nextInt(rows);
        final pos = (x, y);

        if (pos == startPos || pos == exitPos || blocked.contains(pos)) {
          continue;
        }

        blocked.add(pos);
        if (_shortestPathLength(cols, rows, startPos, exitPos, blocked) != null) {
          final type = obstacleTypes[_random.nextInt(obstacleTypes.length)];
          staticObstacles[pos] = StaticObstacle(type: type, x: x, y: y);
          placed++;
        } else {
          blocked.remove(pos);
        }
      }
    }

    // 3. Colocar coleccionables en casillas transitables alcanzables
    final reachable = _reachableCells(cols, rows, startPos, blocked)
      ..remove(startPos)
      ..remove(exitPos);
    final reachableList = reachable.toList()..shuffle(_random);

    final gifts = <GiftItem>[];
    final targetGifts = min(collectibleCount, reachableList.length);
    for (int i = 0; i < targetGifts; i++) {
      final cell = reachableList[i];
      gifts.add(
        GiftItem(
          id: 'collectible_${i + 1}',
          type: i == 0 ? 'coin' : 'gift',
          x: cell.$1,
          y: cell.$2,
          value: i == 0 ? 10 : 50,
        ),
      );
    }

    final shortestPath = _shortestPathLength(cols, rows, startPos, exitPos, blocked) ?? (cols + rows);
    final int maxSteps = shortestPath + max<int>(4, collectibleCount * 2);

    return LevelDefinition(
      id: id ?? 'level_${levelNumber.toString().padLeft(2, '0')}',
      levelNumber: levelNumber,
      templateId: template.id,
      theme: template.id,
      gridSize: max(cols, rows),
      cols: cols,
      rows: rows,
      startPos: startPos,
      exitPos: exitPos,
      staticObstacles: staticObstacles,
      connectedAreas: connectedAreas,
      obstacles: const [],
      gifts: gifts,
      specialTiles: const [],
      maxSteps: maxSteps,
    );
  }

  /// Intenta colocar un tramo recto (horizontal o vertical) de longitud >= 2
  /// para que todas las casillas encajen con las variantes `up/down/up_down` o `left/right/left_right`.
  ConnectedArea? _tryPlaceConnectedArea({
    required String type,
    required int cols,
    required int rows,
    required (int, int) startPos,
    required (int, int) exitPos,
    required Set<(int, int)> blocked,
    required List<ConnectedArea> existingAreas,
    required int minLength,
    required int maxLength,
  }) {
    final sameTypeCells = <(int, int)>{};
    for (final area in existingAreas) {
      if (area.type == type) {
        sameTypeCells.addAll(area.cells);
      }
    }

    final effectiveMin = max(2, minLength);

    for (int attempt = 0; attempt < 40; attempt++) {
      final isHorizontal = _random.nextBool();
      final axisLimit = isHorizontal ? cols : rows;
      if (axisLimit < effectiveMin) continue;

      final effectiveMax = min(max(effectiveMin, maxLength), axisLimit);
      final length = effectiveMin + _random.nextInt(effectiveMax - effectiveMin + 1);

      final startX = isHorizontal ? _random.nextInt(cols - length + 1) : _random.nextInt(cols);
      final startY = isHorizontal ? _random.nextInt(rows) : _random.nextInt(rows - length + 1);

      final candidate = <(int, int)>[];
      bool valid = true;

      for (int i = 0; i < length; i++) {
        final cx = isHorizontal ? startX + i : startX;
        final cy = isHorizontal ? startY : startY + i;
        final cell = (cx, cy);

        if (cell == startPos || cell == exitPos || blocked.contains(cell)) {
          valid = false;
          break;
        }

        // Evitar adyacencia ortogonal con otra área del mismo tipo para no crear esquinas/T
        final neighbors = [
          (cx, cy - 1),
          (cx, cy + 1),
          (cx - 1, cy),
          (cx + 1, cy),
        ];
        if (neighbors.any(sameTypeCells.contains)) {
          valid = false;
          break;
        }

        candidate.add(cell);
      }

      if (!valid) continue;

      final testBlocked = {...blocked, ...candidate};
      if (_shortestPathLength(cols, rows, startPos, exitPos, testBlocked) != null) {
        return ConnectedArea(type: type, cells: candidate);
      }
    }

    return null;
  }

  /// Calcula la distancia mínima entre [start] y [goal] usando BFS, o `null` si no hay camino.
  int? _shortestPathLength(
    int cols,
    int rows,
    (int, int) start,
    (int, int) goal,
    Set<(int, int)> blocked,
  ) {
    final visited = <(int, int)>{start};
    final queue = Queue<((int, int), int)>()..add((start, 0));

    while (queue.isNotEmpty) {
      final (current, dist) = queue.removeFirst();
      if (current == goal) return dist;

      for (final next in [
        (current.$1, current.$2 - 1),
        (current.$1, current.$2 + 1),
        (current.$1 - 1, current.$2),
        (current.$1 + 1, current.$2),
      ]) {
        if (next.$1 < 0 || next.$1 >= cols || next.$2 < 0 || next.$2 >= rows) {
          continue;
        }
        if (blocked.contains(next) || visited.contains(next)) {
          continue;
        }
        visited.add(next);
        queue.add((next, dist + 1));
      }
    }
    return null;
  }

  /// Devuelve todas las casillas alcanzables desde [start].
  Set<(int, int)> _reachableCells(
    int cols,
    int rows,
    (int, int) start,
    Set<(int, int)> blocked,
  ) {
    final visited = <(int, int)>{start};
    final queue = Queue<(int, int)>()..add(start);

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      for (final next in [
        (current.$1, current.$2 - 1),
        (current.$1, current.$2 + 1),
        (current.$1 - 1, current.$2),
        (current.$1 + 1, current.$2),
      ]) {
        if (next.$1 < 0 || next.$1 >= cols || next.$2 < 0 || next.$2 >= rows) {
          continue;
        }
        if (blocked.contains(next) || visited.contains(next)) {
          continue;
        }
        visited.add(next);
        queue.add(next);
      }
    }
    return visited;
  }
}
