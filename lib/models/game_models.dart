/// Tipos de comandos que el jugador puede programar en su plan
enum ActionType {
  moveUp,
  moveDown,
  moveLeft,
  moveRight,
  jump,
  wait,
  pickup,
}

extension ActionTypeExtension on ActionType {
  String get iconSymbol {
    switch (this) {
      case ActionType.moveUp:
        return '⬆️';
      case ActionType.moveDown:
        return '⬇️';
      case ActionType.moveLeft:
        return '⬅️';
      case ActionType.moveRight:
        return '➡️';
      case ActionType.jump:
        return '🦘';
      case ActionType.wait:
        return '⏳';
      case ActionType.pickup:
        return '🖐️';
    }
  }

  /// Desplazamiento en la cuadrícula (dx, dy)
  (int dx, int dy) get delta {
    switch (this) {
      case ActionType.moveUp:
        return (0, -1);
      case ActionType.moveDown:
        return (0, 1);
      case ActionType.moveLeft:
        return (-1, 0);
      case ActionType.moveRight:
        return (1, 0);
      case ActionType.jump:
        // El salto se evalúa según la orientación actual o se desplaza 2 casillas
        return (0, -2);
      case ActionType.wait:
      case ActionType.pickup:
        return (0, 0);
    }
  }
}

/// Obstáculo estático colocado en una casilla del tablero (ej: fence, roca, water, reef, red)
class StaticObstacle {
  final String type;
  final int x;
  final int y;
  final String? variant;
  final bool isConnected;

  const StaticObstacle({
    required this.type,
    required this.x,
    required this.y,
    this.variant,
    this.isConnected = false,
  });

  StaticObstacle copyWith({
    String? type,
    int? x,
    int? y,
    String? variant,
    bool? isConnected,
  }) {
    return StaticObstacle(
      type: type ?? this.type,
      x: x ?? this.x,
      y: y ?? this.y,
      variant: variant ?? this.variant,
      isConnected: isConnected ?? this.isConnected,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'x': x,
      'y': y,
      if (variant != null) 'variant': variant,
    };
  }
}

/// Grupo de casillas conectadas del mismo tipo (ej: un tramo de agua `floor_water_*`)
class ConnectedArea {
  final String type;
  final List<(int x, int y)> cells;

  const ConnectedArea({
    required this.type,
    required this.cells,
  });

  factory ConnectedArea.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'water';
    final rawCells = json['cells'] as List? ?? const [];
    final cells = <(int x, int y)>[];
    for (final cell in rawCells) {
      if (cell is Map<String, dynamic>) {
        cells.add((cell['x'] as int? ?? 0, cell['y'] as int? ?? 0));
      }
    }
    return ConnectedArea(type: type, cells: cells);
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'cells': cells.map((c) => {'x': c.$1, 'y': c.$2}).toList(),
    };
  }
}

/// Dirección de movimiento para obstáculos dinámicos
enum Direction {
  up,
  down,
  left,
  right,
}

/// Obstáculo móvil que patrulla en cada turno (ej. zombie_fat, zombie_thin, tiburón)
class MovingObstacle {
  final String id;
  final String name;
  final String emoji;
  final String? spriteAsset;
  int x;
  int y;
  Direction direction;
  final int minCoord;
  final int maxCoord;
  final bool isHorizontal;
  final int speed;
  final String obstacleType;

  MovingObstacle({
    required this.id,
    required this.name,
    required this.emoji,
    this.spriteAsset,
    required this.x,
    required this.y,
    required this.direction,
    required this.minCoord,
    required this.maxCoord,
    this.isHorizontal = true,
    this.speed = 1,
    this.obstacleType = 'walker',
  });

  /// Resuelve el spritesheet por defecto para los tipos conocidos de enemigos animados.
  static String? defaultSpriteForType(String type) {
    switch (type) {
      case 'zombie_fat':
        return 'assets/images/characteres/zombie_fat.png';
      case 'zombie_thin':
        return 'assets/images/characteres/zombie_thin.png';
      case 'shark':
        return 'assets/images/characteres/shark.png';
      case 'fish':
        return 'assets/images/characteres/fish.png';
      default:
        return null;
    }
  }

  /// Velocidad por defecto según el tipo (`zombie_thin` y `fish` corren x2; `zombie_fat` y `shark` x1).
  static int defaultSpeedForType(String type) {
    switch (type) {
      case 'zombie_thin':
      case 'fish':
        return 2;
      case 'shark':
      case 'zombie_fat':
      default:
        return 1;
    }
  }

  /// Nombre por defecto según el tipo.
  static String defaultNameForType(String type) {
    switch (type) {
      case 'zombie_fat':
        return 'Zombie Fat';
      case 'zombie_thin':
        return 'Zombie Thin';
      case 'shark':
        return 'Shark';
      case 'fish':
        return 'Fish';
      default:
        return 'Zombie';
    }
  }

  /// Avanza según su velocidad en la dirección actual. Si llega al límite o a un obstáculo, invierte su rumbo.
  void step({
    int? cols,
    int? rows,
    Set<(int, int)> blockedCells = const {},
  }) {
    for (int i = 0; i < speed; i++) {
      stepSingle(cols: cols, rows: rows, blockedCells: blockedCells);
    }
  }

  /// Avanza una sola casilla en su dirección actual.
  /// Si choca con el límite del tablero, `[minCoord, maxCoord]` o un obstáculo estático,
  /// invierte la dirección y avanza en sentido contrario (si está libre).
  /// Devuelve `true` si se desplazó de casilla.
  bool stepSingle({
    int? cols,
    int? rows,
    Set<(int, int)> blockedCells = const {},
  }) {
    (int, int) nextCellFor(Direction dir) {
      switch (dir) {
        case Direction.up:
          return (x, y - 1);
        case Direction.down:
          return (x, y + 1);
        case Direction.left:
          return (x - 1, y);
        case Direction.right:
          return (x + 1, y);
      }
    }

    Direction opposite(Direction dir) {
      switch (dir) {
        case Direction.up:
          return Direction.down;
        case Direction.down:
          return Direction.up;
        case Direction.left:
          return Direction.right;
        case Direction.right:
          return Direction.left;
      }
    }

    bool canEnter((int, int) cell) {
      final (nx, ny) = cell;
      if (cols != null && (nx < 0 || nx >= cols)) return false;
      if (rows != null && (ny < 0 || ny >= rows)) return false;
      if (isHorizontal) {
        if (nx < minCoord || nx > maxCoord) return false;
      } else {
        if (ny < minCoord || ny > maxCoord) return false;
      }
      if (blockedCells.contains(cell)) return false;
      return true;
    }

    final forward = nextCellFor(direction);
    if (canEnter(forward)) {
      x = forward.$1;
      y = forward.$2;
      return true;
    }

    final reversedDir = opposite(direction);
    final backward = nextCellFor(reversedDir);
    direction = reversedDir;
    if (canEnter(backward)) {
      x = backward.$1;
      y = backward.$2;
      return true;
    }

    return false;
  }

  MovingObstacle copy() {
    return MovingObstacle(
      id: id,
      name: name,
      emoji: emoji,
      spriteAsset: spriteAsset,
      x: x,
      y: y,
      direction: direction,
      minCoord: minCoord,
      maxCoord: maxCoord,
      isHorizontal: isHorizontal,
      speed: speed,
      obstacleType: obstacleType,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      if (spriteAsset != null) 'spriteAsset': spriteAsset,
      'type': obstacleType,
      'x': x,
      'y': y,
      'direction': direction.name,
      'minCoord': minCoord,
      'maxCoord': maxCoord,
      'axis': isHorizontal ? 'horizontal' : 'vertical',
      'speed': speed,
    };
  }
}

/// Regalo o coleccionable en el tablero
class GiftItem {
  final String id;
  final String type;
  final int x;
  final int y;
  final int value;
  bool isCollected;

  GiftItem({
    this.id = '',
    this.type = 'gift',
    required this.x,
    required this.y,
    this.value = 10,
    this.isCollected = false,
  });

  GiftItem copy() => GiftItem(
        id: id,
        type: type,
        x: x,
        y: y,
        value: value,
        isCollected: isCollected,
      );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'x': x,
      'y': y,
      'value': value,
    };
  }
}

/// Portal emparejado por color que teletransporta al personaje y a los enemigos
/// desde `(x, y)` hacia `linkedPos`.
class PortalTile {
  final int x;
  final int y;
  final String color;
  final (int x, int y) linkedPos;

  const PortalTile({
    required this.x,
    required this.y,
    required this.color,
    required this.linkedPos,
  });
}

/// Estado global del juego
enum GamePlayStatus {
  planning,
  executing,
  victory,
  defeat,
}

enum DefeatReason {
  hitObstacle,
  fellInWater,
  outOfBounds,
  jumpFailed,
}
