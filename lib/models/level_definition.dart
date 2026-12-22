import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'game_models.dart';
import 'level_template.dart';

/// Casilla interactiva especial (para futuras mecánicas: portales, cintas transportadoras, etc.)
class SpecialTile {
  final String type;
  final int x;
  final int y;
  final Map<String, dynamic> properties;

  const SpecialTile({
    required this.type,
    required this.x,
    required this.y,
    this.properties = const {},
  });

  factory SpecialTile.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'unknown';
    final x = json['x'] as int? ?? 0;
    final y = json['y'] as int? ?? 0;
    final props = Map<String, dynamic>.from(json)
      ..remove('type')
      ..remove('x')
      ..remove('y');
    return SpecialTile(type: type, x: x, y: y, properties: props);
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'x': x,
      'y': y,
      ...properties,
    };
  }
}

class LevelDefinition {
  final String id;
  final int levelNumber;
  final String templateId;
  final String theme;
  final int gridSize; // max(cols, rows)
  final int cols;
  final int rows;
  final (int x, int y) startPos;
  final (int x, int y) exitPos;
  final Map<(int x, int y), StaticObstacle> staticObstacles;
  final List<ConnectedArea> connectedAreas;
  final List<MovingObstacle> obstacles;
  final List<GiftItem> gifts;
  final List<SpecialTile> specialTiles;
  final Map<(int x, int y), PortalTile> portals;
  final int maxSteps;

  LevelDefinition({
    this.id = '',
    required this.levelNumber,
    String? templateId,
    this.theme = 'default',
    required this.gridSize,
    int? cols,
    int? rows,
    required this.startPos,
    required this.exitPos,
    Map<(int x, int y), StaticObstacle> staticObstacles = const {},
    this.connectedAreas = const [],
    required this.obstacles,
    required this.gifts,
    this.specialTiles = const [],
    this.maxSteps = 12,
  })  : cols = cols ?? gridSize,
        rows = rows ?? gridSize,
        templateId = templateId ?? LevelTemplates.resolve(null, theme: theme).id,
        staticObstacles = _buildResolvedObstacleMap(
          staticObstacles: staticObstacles,
          connectedAreas: connectedAreas,
          template: LevelTemplates.resolve(templateId, theme: theme),
        ),
        portals = _buildPortalMap(specialTiles);

  LevelTemplate get template => LevelTemplates.resolve(templateId, theme: theme);

  /// Empareja automáticamente todos los portales del mismo color definidos en `specialTiles`.
  static Map<(int x, int y), PortalTile> _buildPortalMap(List<SpecialTile> specialTiles) {
    final groupedByColor = <String, List<SpecialTile>>{};
    for (final tile in specialTiles) {
      if (tile.type.toLowerCase().trim() != 'portal') continue;
      final color = (tile.properties['color'] as String? ?? 'red').toLowerCase().trim();
      groupedByColor.putIfAbsent(color, () => []).add(tile);
    }

    final result = <(int x, int y), PortalTile>{};
    for (final entry in groupedByColor.entries) {
      final color = entry.key;
      final list = entry.value;
      if (list.length < 2) continue;

      // Emparejar en pares (0 <-> 1, 2 <-> 3, ...; o ciclo si hubiera >2 del mismo color)
      for (int i = 0; i < list.length; i++) {
        final current = list[i];
        final target = list[(i + 1) % list.length];
        result[(current.x, current.y)] = PortalTile(
          x: current.x,
          y: current.y,
          color: color,
          linkedPos: (target.x, target.y),
        );
      }
    }

    return Map.unmodifiable(result);
  }

  /// Combina obstáculos estáticos individuales y áreas conectadas, resolviendo
  /// automáticamente las variantes de conexión (`up`, `down`, `up_down`, `left`, `right`, `left_right`).
  static Map<(int x, int y), StaticObstacle> _buildResolvedObstacleMap({
    required Map<(int x, int y), StaticObstacle> staticObstacles,
    required List<ConnectedArea> connectedAreas,
    required LevelTemplate template,
  }) {
    final merged = <(int x, int y), StaticObstacle>{...staticObstacles};

    for (final area in connectedAreas) {
      for (final cell in area.cells) {
        merged[cell] = StaticObstacle(
          type: area.type,
          x: cell.$1,
          y: cell.$2,
          isConnected: true,
        );
      }
    }

    final resolved = <(int x, int y), StaticObstacle>{};
    for (final entry in merged.entries) {
      final pos = entry.key;
      final obs = entry.value;
      final isConnected = obs.isConnected || template.isConnectedType(obs.type);

      if (isConnected && obs.variant == null) {
        final hasUp = merged[(pos.$1, pos.$2 - 1)]?.type == obs.type;
        final hasDown = merged[(pos.$1, pos.$2 + 1)]?.type == obs.type;
        final hasLeft = merged[(pos.$1 - 1, pos.$2)]?.type == obs.type;
        final hasRight = merged[(pos.$1 + 1, pos.$2)]?.type == obs.type;

        final variant = ConnectedTileSet.resolveVariant(
          hasUp: hasUp,
          hasDown: hasDown,
          hasLeft: hasLeft,
          hasRight: hasRight,
        );
        resolved[pos] = obs.copyWith(variant: variant, isConnected: true);
      } else {
        resolved[pos] = obs.copyWith(isConnected: isConnected);
      }
    }

    return Map.unmodifiable(resolved);
  }

  factory LevelDefinition.fromJson(Map<String, dynamic> json) {
    final gridMap = json['grid'] as Map<String, dynamic>? ?? {};
    final cols = gridMap['cols'] as int? ?? 5;
    final rows = gridMap['rows'] as int? ?? 5;
    final gridSize = cols > rows ? cols : rows;

    final startMap = json['start'] as Map<String, dynamic>? ?? {'x': 0, 'y': 0};
    final exitMap = json['exit'] as Map<String, dynamic>? ?? {'x': 0, 'y': 0};
    final startPos = (startMap['x'] as int? ?? 0, startMap['y'] as int? ?? 0);
    final exitPos = (exitMap['x'] as int? ?? 0, exitMap['y'] as int? ?? 0);

    final theme = json['theme'] as String? ?? 'default';
    final templateId = json['template'] as String? ?? LevelTemplates.resolve(null, theme: theme).id;

    final staticObstacleMap = <(int x, int y), StaticObstacle>{};
    if (json['staticObstacles'] is List) {
      for (final item in json['staticObstacles']) {
        if (item is Map<String, dynamic>) {
          final x = item['x'] as int? ?? 0;
          final y = item['y'] as int? ?? 0;
          final type = item['type'] as String? ?? 'fence';
          final variant = item['variant'] as String?;
          staticObstacleMap[(x, y)] = StaticObstacle(
            type: type,
            x: x,
            y: y,
            variant: variant,
          );
        }
      }
    }

    final connectedAreas = <ConnectedArea>[];
    if (json['connectedAreas'] is List) {
      for (final item in json['connectedAreas']) {
        if (item is Map<String, dynamic>) {
          connectedAreas.add(ConnectedArea.fromJson(item));
        }
      }
    }

    final obstacles = <MovingObstacle>[];
    if (json['movingObstacles'] is List) {
      for (final item in json['movingObstacles']) {
        if (item is Map<String, dynamic>) {
          final obstacleType = item['type'] as String? ?? 'walker';
          final dirStr = (item['direction'] as String? ?? 'right').toLowerCase().trim();
          Direction dir;
          switch (dirStr) {
            case 'up':
            case 'arr':
            case 'arriba':
              dir = Direction.up;
              break;
            case 'down':
            case 'aba':
            case 'abajo':
              dir = Direction.down;
              break;
            case 'left':
            case 'izq':
            case 'izquierda':
              dir = Direction.left;
              break;
            default:
              dir = Direction.right;
          }

          final axisStr = item['axis'] as String?;
          final isHorizontal = axisStr != null
              ? axisStr == 'horizontal'
              : (dir == Direction.left || dir == Direction.right);

          final spriteAsset = item['spriteAsset'] as String? ??
              MovingObstacle.defaultSpriteForType(obstacleType);
          final speed = item['speed'] as int? ??
              MovingObstacle.defaultSpeedForType(obstacleType);
          final name = item['name'] as String? ??
              MovingObstacle.defaultNameForType(obstacleType);

          obstacles.add(
            MovingObstacle(
              id: item['id'] as String? ?? '${obstacleType}_${obstacles.length}',
              name: name,
              emoji: item['emoji'] as String? ?? '🧟',
              spriteAsset: spriteAsset,
              x: item['x'] as int? ?? 0,
              y: item['y'] as int? ?? 0,
              direction: dir,
              minCoord: item['minCoord'] as int? ?? 0,
              maxCoord: item['maxCoord'] as int? ?? (isHorizontal ? cols - 1 : rows - 1),
              isHorizontal: isHorizontal,
              speed: speed,
              obstacleType: obstacleType,
            ),
          );
        }
      }
    }

    final gifts = <GiftItem>[];
    if (json['collectibles'] is List) {
      for (final item in json['collectibles']) {
        if (item is Map<String, dynamic>) {
          gifts.add(
            GiftItem(
              id: item['id'] as String? ?? '',
              type: item['type'] as String? ?? 'gift',
              x: item['x'] as int? ?? 0,
              y: item['y'] as int? ?? 0,
              value: item['value'] as int? ?? 10,
            ),
          );
        }
      }
    }

    final specials = <SpecialTile>[];
    if (json['specialTiles'] is List) {
      for (final item in json['specialTiles']) {
        if (item is Map<String, dynamic>) {
          specials.add(SpecialTile.fromJson(item));
        }
      }
    }

    return LevelDefinition(
      id: json['id'] as String? ?? '',
      levelNumber: json['levelNumber'] as int? ?? 1,
      templateId: templateId,
      theme: theme,
      gridSize: gridSize,
      cols: cols,
      rows: rows,
      startPos: startPos,
      exitPos: exitPos,
      staticObstacles: staticObstacleMap,
      connectedAreas: connectedAreas,
      obstacles: obstacles,
      gifts: gifts,
      specialTiles: specials,
      maxSteps: json['maxSteps'] as int? ?? 12,
    );
  }

  Map<String, dynamic> toJson() {
    // Excluir de staticObstacles las celdas ya representadas en connectedAreas
    final connectedCellKeys = <(int, int)>{};
    for (final area in connectedAreas) {
      connectedCellKeys.addAll(area.cells);
    }

    final standaloneObstacles = staticObstacles.entries
        .where((e) => !connectedCellKeys.contains(e.key))
        .map((e) => e.value.toJson())
        .toList();

    return {
      'id': id,
      'levelNumber': levelNumber,
      'template': templateId,
      'theme': theme,
      'grid': {
        'cols': cols,
        'rows': rows,
      },
      'start': {'x': startPos.$1, 'y': startPos.$2},
      'exit': {'x': exitPos.$1, 'y': exitPos.$2},
      'maxSteps': maxSteps,
      'staticObstacles': standaloneObstacles,
      'connectedAreas': connectedAreas.map((a) => a.toJson()).toList(),
      'movingObstacles': obstacles.map((o) => o.toJson()).toList(),
      'collectibles': gifts.map((g) => g.toJson()).toList(),
      'specialTiles': specialTiles.map((s) => s.toJson()).toList(),
    };
  }

  String toJsonString({bool pretty = true}) {
    if (pretty) {
      return const JsonEncoder.withIndent('  ').convert(toJson());
    }
    return json.encode(toJson());
  }

  static Future<LevelDefinition> fromAsset(String assetPath) async {
    final jsonString = await rootBundle.loadString(assetPath);
    final data = json.decode(jsonString) as Map<String, dynamic>;
    return LevelDefinition.fromJson(data);
  }
}

class GameLevels {
  static const List<String> assetPaths = [
    'assets/levels/level_01.json',
    'assets/levels/level_02.json',
  ];

  static List<LevelDefinition> getLevels() {
    return [
      // NIVEL 1 (land): Introducción 5x5 con agua conectada, vallas y roca
      LevelDefinition(
        id: 'level_01',
        levelNumber: 1,
        templateId: 'land',
        theme: 'urban_zombie',
        gridSize: 5,
        startPos: (1, 4),
        exitPos: (4, 0),
        staticObstacles: {
          (2, 2): const StaticObstacle(type: 'fence', x: 2, y: 2),
          (1, 2): const StaticObstacle(type: 'roca', x: 1, y: 2),
        },
        connectedAreas: const [
          ConnectedArea(
            type: 'water',
            cells: [(0, 2), (0, 3), (0, 4)],
          ),
        ],
        obstacles: [
          MovingObstacle(
            id: 'zombie_fat_1',
            name: 'Zombie Fat',
            emoji: '🧟',
            spriteAsset: 'assets/images/characteres/zombie_fat.png',
            x: 0,
            y: 1,
            direction: Direction.right,
            minCoord: 0,
            maxCoord: 4,
            isHorizontal: true,
            speed: 1,
            obstacleType: 'zombie_fat',
          ),
          MovingObstacle(
            id: 'zombie_thin_1',
            name: 'Zombie Thin',
            emoji: '🧟',
            spriteAsset: 'assets/images/characteres/zombie_thin.png',
            x: 4,
            y: 3,
            direction: Direction.left,
            minCoord: 0,
            maxCoord: 4,
            isHorizontal: true,
            speed: 2,
            obstacleType: 'zombie_thin',
          ),
        ],
        gifts: [
          GiftItem(id: 'coin_1', type: 'coin', x: 3, y: 3, value: 10),
          GiftItem(id: 'medkit_1', type: 'gift', x: 0, y: 0, value: 50),
        ],
        maxSteps: 12,
      ),

      // NIVEL 2 (sea): Escenario marino 5x5 con arrecifes, redes y barco de salida
      LevelDefinition(
        id: 'level_02',
        levelNumber: 2,
        templateId: 'sea',
        theme: 'underwater',
        gridSize: 5,
        startPos: (0, 4),
        exitPos: (4, 0),
        staticObstacles: {
          (1, 3): const StaticObstacle(type: 'reef', x: 1, y: 3),
          (2, 2): const StaticObstacle(type: 'red', x: 2, y: 2),
          (3, 2): const StaticObstacle(type: 'reef', x: 3, y: 2),
          (1, 1): const StaticObstacle(type: 'red', x: 1, y: 1),
        },
        obstacles: [
          MovingObstacle(
            id: 'shark_patrol_1',
            name: 'Shark',
            emoji: '🦈',
            spriteAsset: 'assets/images/characteres/shark.png',
            x: 0,
            y: 2,
            direction: Direction.right,
            minCoord: 0,
            maxCoord: 1,
            isHorizontal: true,
            speed: 1,
            obstacleType: 'shark',
          ),
        ],
        gifts: [
          GiftItem(id: 'pearl_1', type: 'coin', x: 3, y: 4, value: 20),
          GiftItem(id: 'chest_1', type: 'gift', x: 0, y: 0, value: 50),
        ],
        maxSteps: 12,
      ),

      // NIVEL 3 (land): Agua conectada horizontal + Cocodrilo móvil vertical + Rocas y Vallas
      LevelDefinition(
        id: 'level_03',
        levelNumber: 3,
        templateId: 'land',
        theme: 'land',
        gridSize: 5,
        startPos: (2, 4),
        exitPos: (4, 0),
        staticObstacles: {
          (4, 2): const StaticObstacle(type: 'fence', x: 4, y: 2),
          (0, 3): const StaticObstacle(type: 'roca', x: 0, y: 3),
        },
        connectedAreas: const [
          ConnectedArea(
            type: 'water',
            cells: [(0, 2), (1, 2)],
          ),
          ConnectedArea(
            type: 'water',
            cells: [(3, 1), (3, 2), (3, 3)],
          ),
        ],
        obstacles: [
          MovingObstacle(
            id: 'croc_1',
            name: 'Cocodrilo',
            emoji: '🐊',
            x: 2,
            y: 1,
            direction: Direction.down,
            minCoord: 0,
            maxCoord: 3,
            isHorizontal: false,
          ),
        ],
        gifts: [
          GiftItem(id: 'gift_1', x: 0, y: 1),
          GiftItem(id: 'gift_2', x: 4, y: 3),
        ],
        maxSteps: 14,
      ),
    ];
  }
}
