import 'package:flutter/material.dart';
import 'game_models.dart';

/// Paleta visual del HUD, fondo, marco del tablero y botones 3D para cada plantilla.
class GameUiTheme {
  final String? backgroundAsset;
  final List<Color> backgroundGradient;
  final Color lightRayColor;
  final bool showUnderwaterBubbles;

  // Marco del tablero
  final Color frameTop;
  final Color frameBottom;
  final Color frameBorderDark;
  final Color frameHighlight;
  final Color rivetColor;

  // Botones 3D y HUD
  final Color buttonTop;
  final Color buttonBottom;
  final Color buttonBorderLight;
  final Color buttonBorderDark;
  final Color primaryActionTop;
  final Color primaryActionBottom;
  final Color primaryActionGlow;

  const GameUiTheme({
    this.backgroundAsset,
    required this.backgroundGradient,
    required this.lightRayColor,
    this.showUnderwaterBubbles = false,
    required this.frameTop,
    required this.frameBottom,
    required this.frameBorderDark,
    required this.frameHighlight,
    required this.rivetColor,
    required this.buttonTop,
    required this.buttonBottom,
    required this.buttonBorderLight,
    required this.buttonBorderDark,
    required this.primaryActionTop,
    required this.primaryActionBottom,
    required this.primaryActionGlow,
  });

  static const GameUiTheme sea = GameUiTheme(
    backgroundAsset: 'assets/images/backgrounds/background_sea.jpeg',
    backgroundGradient: [
      Color(0xFF1F7FA3),
      Color(0xFF0E4F78),
      Color(0xFF072B49),
      Color(0xFF041A30),
    ],
    lightRayColor: Color(0xFF8BE8FF),
    showUnderwaterBubbles: true,
    frameTop: Color(0xFF5FAEC2),
    frameBottom: Color(0xFF285C75),
    frameBorderDark: Color(0xFF0D2E42),
    frameHighlight: Color(0xFFB3EEFF),
    rivetColor: Color(0xFF9AD9E8),
    buttonTop: Color(0xFF4CA5BC),
    buttonBottom: Color(0xFF1D627A),
    buttonBorderLight: Color(0xFFA7ECFF),
    buttonBorderDark: Color(0xFF0C3447),
    primaryActionTop: Color(0xFF43E8F0),
    primaryActionBottom: Color(0xFF0FA3B8),
    primaryActionGlow: Color(0xFF2CE9F5),
  );

  static const GameUiTheme land = GameUiTheme(
    backgroundAsset: 'assets/images/backgrounds/background_city.jpeg',
    backgroundGradient: [
      Color(0xFF2F5E4E),
      Color(0xFF1D3F38),
      Color(0xFF132927),
      Color(0xFF0B191B),
    ],
    lightRayColor: Color(0xFFA8F0C6),
    showUnderwaterBubbles: false,
    frameTop: Color(0xFF7B8D78),
    frameBottom: Color(0xFF3E4E44),
    frameBorderDark: Color(0xFF1B2520),
    frameHighlight: Color(0xFFC5D8BF),
    rivetColor: Color(0xFFB4C5AE),
    buttonTop: Color(0xFF5B8C74),
    buttonBottom: Color(0xFF2C5444),
    buttonBorderLight: Color(0xFFAEE5C6),
    buttonBorderDark: Color(0xFF153127),
    primaryActionTop: Color(0xFF4AE89C),
    primaryActionBottom: Color(0xFF159E63),
    primaryActionGlow: Color(0xFF32E690),
  );
}

/// Configuración de un obstáculo estático con fondo transparente que se dibuja
/// encima de la casilla transitable base (ej: fence, roca, reef, red).
class StaticObstacleConfig {
  final String type;
  final String assetPath;
  final DefeatReason defeatReason;
  final bool replacesBaseTile;

  const StaticObstacleConfig({
    required this.type,
    required this.assetPath,
    this.defeatReason = DefeatReason.hitObstacle,
    this.replacesBaseTile = false,
  });
}

/// Configuración de un conjunto de obstáculos conectados cuyas piezas se enlazan
/// entre casillas adyacentes (ej: floor_water_down -> floor_water_up_down -> floor_water_up).
class ConnectedTileSet {
  final String type;
  final String assetPrefix;
  final DefeatReason defeatReason;
  final bool replacesBaseTile;
  final String defaultVariant;

  const ConnectedTileSet({
    required this.type,
    required this.assetPrefix,
    this.defeatReason = DefeatReason.fellInWater,
    this.replacesBaseTile = true,
    this.defaultVariant = 'down',
  });

  static const Set<String> validVariants = {
    'up',
    'down',
    'up_down',
    'left',
    'right',
    'left_right',
  };

  /// Devuelve la ruta del asset para una variante dada.
  String assetForVariant(String? variant) {
    final resolved =
        (variant != null && validVariants.contains(variant)) ? variant : defaultVariant;
    return '${assetPrefix}_$resolved.png';
  }

  /// Resuelve automáticamente la variante de conexión según las casillas
  /// adyacentes del mismo tipo.
  static String resolveVariant({
    required bool hasUp,
    required bool hasDown,
    required bool hasLeft,
    required bool hasRight,
  }) {
    if (hasUp && hasDown) return 'up_down';
    if (hasLeft && hasRight) return 'left_right';
    if (hasDown) return 'down';
    if (hasUp) return 'up';
    if (hasRight) return 'right';
    if (hasLeft) return 'left';
    return 'down';
  }
}

/// Plantilla visual y de reglas de terreno para un bioma/tema de nivel (land, sea, etc.).
class LevelTemplate {
  final String id;
  final String walkableAsset;
  final String exitAsset;
  final String playerSpriteAsset;
  final GameUiTheme uiTheme;
  final Map<String, StaticObstacleConfig> obstacles;
  final Map<String, ConnectedTileSet> connectedSets;
  final String defaultMovingObstacleEmoji;

  const LevelTemplate({
    required this.id,
    required this.walkableAsset,
    required this.exitAsset,
    this.playerSpriteAsset = 'assets/images/characteres/boy.png',
    this.uiTheme = GameUiTheme.land,
    required this.obstacles,
    this.connectedSets = const {},
    this.defaultMovingObstacleEmoji = '🧟',
  });

  List<String> get staticObstacleTypes => obstacles.keys.toList(growable: false);
  List<String> get connectedObstacleTypes => connectedSets.keys.toList(growable: false);

  bool isConnectedType(String type) => connectedSets.containsKey(type);

  bool replacesBaseTile(String type) {
    final connected = connectedSets[type];
    if (connected != null) return connected.replacesBaseTile;
    return obstacles[type]?.replacesBaseTile ?? false;
  }

  DefeatReason defeatReasonFor(String type) {
    final connected = connectedSets[type];
    if (connected != null) return connected.defeatReason;
    return obstacles[type]?.defeatReason ?? DefeatReason.hitObstacle;
  }

  /// Resuelve la ruta del asset para un portal de un color dado en esta plantilla
  /// (ej: `portal_land_red.png`, `portal_sea_green.png`).
  String portalAssetForColor(String color) {
    final normalized = color.toLowerCase().trim();
    return 'assets/images/tiles/portal_${id}_$normalized.png';
  }

  /// Resuelve la ruta del asset para un obstáculo (estático o conectado).
  /// Si el tipo no existe en esta plantilla, intenta buscar un asset por convención.
  String? assetForObstacle(String type, {String? variant}) {
    final connected = connectedSets[type];
    if (connected != null) {
      return connected.assetForVariant(variant);
    }
    final obstacle = obstacles[type];
    if (obstacle != null) {
      return obstacle.assetPath;
    }
    return null;
  }
}

/// Registro centralizado de plantillas de nivel disponibles.
class LevelTemplates {
  static const LevelTemplate land = LevelTemplate(
    id: 'land',
    walkableAsset: 'assets/images/tiles/floor.png',
    exitAsset: 'assets/images/tiles/van.png',
    uiTheme: GameUiTheme.land,
    defaultMovingObstacleEmoji: '🧟',
    obstacles: {
      'fence': StaticObstacleConfig(
        type: 'fence',
        assetPath: 'assets/images/tiles/fence.png',
      ),
      'roca': StaticObstacleConfig(
        type: 'roca',
        assetPath: 'assets/images/tiles/roca.png',
      ),
      'fire': StaticObstacleConfig(
        type: 'fire',
        assetPath: 'assets/images/tiles/fire.png',
      ),
      'sticks': StaticObstacleConfig(
        type: 'sticks',
        assetPath: 'assets/images/tiles/sticks.png',
      ),
    },
    connectedSets: {
      'water': ConnectedTileSet(
        type: 'water',
        assetPrefix: 'assets/images/tiles/floor_water',
        defeatReason: DefeatReason.fellInWater,
        replacesBaseTile: true,
      ),
    },
  );

  static const LevelTemplate sea = LevelTemplate(
    id: 'sea',
    walkableAsset: 'assets/images/tiles/sea.png',
    exitAsset: 'assets/images/tiles/boat.png',
    playerSpriteAsset: 'assets/images/characteres/diver.png',
    uiTheme: GameUiTheme.sea,
    defaultMovingObstacleEmoji: '🦈',
    obstacles: {
      'reef': StaticObstacleConfig(
        type: 'reef',
        assetPath: 'assets/images/tiles/reef.png',
      ),
      'red': StaticObstacleConfig(
        type: 'red',
        assetPath: 'assets/images/tiles/red.png',
      ),
      'yellowfish': StaticObstacleConfig(
        type: 'yellowfish',
        assetPath: 'assets/images/tiles/yellowfish.png',
      ),
    },
    connectedSets: {},
  );

  static const Map<String, LevelTemplate> registry = {
    'land': land,
    'sea': sea,
  };

  /// Resuelve una plantilla a partir del campo `template` o `theme` del JSON.
  static LevelTemplate resolve(String? templateId, {String? theme}) {
    final key = (templateId ?? theme ?? 'land').toLowerCase().trim();
    if (registry.containsKey(key)) {
      return registry[key]!;
    }
    if (key.contains('sea') || key.contains('ocean') || key.contains('underwater')) {
      return sea;
    }
    return land;
  }
}
