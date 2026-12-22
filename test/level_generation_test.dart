import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:badplan/models/game_models.dart';
import 'package:badplan/models/level_definition.dart';
import 'package:badplan/models/level_template.dart';
import 'package:badplan/services/level_generator.dart';
import 'package:badplan/view_models/game_view_model.dart';

void main() {
  group('Connected water auto-tiling', () {
    test('resolves vertical connected water variants (down -> up_down -> up)', () {
      final level = LevelDefinition(
        levelNumber: 1,
        templateId: 'land',
        gridSize: 5,
        startPos: (2, 4),
        exitPos: (4, 0),
        connectedAreas: const [
          ConnectedArea(
            type: 'water',
            cells: [(0, 1), (0, 2), (0, 3)],
          ),
        ],
        obstacles: const [],
        gifts: const [],
      );

      expect(level.staticObstacles[(0, 1)]?.variant, 'down');
      expect(level.staticObstacles[(0, 2)]?.variant, 'up_down');
      expect(level.staticObstacles[(0, 3)]?.variant, 'up');

      final template = level.template;
      expect(
        template.assetForObstacle('water', variant: level.staticObstacles[(0, 1)]?.variant),
        'assets/images/tiles/floor_water_down.png',
      );
      expect(
        template.assetForObstacle('water', variant: level.staticObstacles[(0, 2)]?.variant),
        'assets/images/tiles/floor_water_up_down.png',
      );
      expect(
        template.assetForObstacle('water', variant: level.staticObstacles[(0, 3)]?.variant),
        'assets/images/tiles/floor_water_up.png',
      );
    });

    test('resolves horizontal connected water variants (right -> left_right -> left)', () {
      final level = LevelDefinition(
        levelNumber: 1,
        templateId: 'land',
        gridSize: 5,
        startPos: (2, 4),
        exitPos: (4, 0),
        connectedAreas: const [
          ConnectedArea(
            type: 'water',
            cells: [(1, 2), (2, 2), (3, 2)],
          ),
        ],
        obstacles: const [],
        gifts: const [],
      );

      expect(level.staticObstacles[(1, 2)]?.variant, 'right');
      expect(level.staticObstacles[(2, 2)]?.variant, 'left_right');
      expect(level.staticObstacles[(3, 2)]?.variant, 'left');
    });
  });

  group('Level templates', () {
    test('land and sea templates resolve expected assets and defeat reasons', () {
      final land = LevelTemplates.resolve('land');
      expect(land.walkableAsset, 'assets/images/tiles/floor.png');
      expect(land.exitAsset, 'assets/images/tiles/van.png');
      expect(land.assetForObstacle('fence'), 'assets/images/tiles/fence.png');
      expect(land.assetForObstacle('roca'), 'assets/images/tiles/roca.png');
      expect(land.assetForObstacle('fire'), 'assets/images/tiles/fire.png');
      expect(land.assetForObstacle('sticks'), 'assets/images/tiles/sticks.png');
      expect(land.defeatReasonFor('fence'), DefeatReason.hitObstacle);
      expect(land.defeatReasonFor('fire'), DefeatReason.hitObstacle);
      expect(land.defeatReasonFor('sticks'), DefeatReason.hitObstacle);
      expect(land.defeatReasonFor('water'), DefeatReason.fellInWater);

      final sea = LevelTemplates.resolve('sea');
      expect(sea.walkableAsset, 'assets/images/tiles/sea.png');
      expect(sea.exitAsset, 'assets/images/tiles/boat.png');
      expect(sea.playerSpriteAsset, 'assets/images/characteres/diver.png');
      expect(sea.assetForObstacle('reef'), 'assets/images/tiles/reef.png');
      expect(sea.assetForObstacle('red'), 'assets/images/tiles/red.png');
      expect(sea.assetForObstacle('yellowfish'), 'assets/images/tiles/yellowfish.png');
      expect(sea.defeatReasonFor('reef'), DefeatReason.hitObstacle);
      expect(sea.defeatReasonFor('red'), DefeatReason.hitObstacle);
      expect(sea.defeatReasonFor('yellowfish'), DefeatReason.hitObstacle);
    });
  });

  group('LevelGenerator & JSON round-trip', () {
    test('generates solvable land level with connected water and round-trips JSON', () {
      final generator = LevelGenerator(seed: 42);
      final generated = generator.generate(
        levelNumber: 5,
        templateId: 'land',
        cols: 5,
        rows: 5,
        staticObstacleCount: 3,
        connectedAreaCount: 1,
        collectibleCount: 2,
      );

      expect(generated.templateId, 'land');
      expect(generated.connectedAreas.length, 1);
      expect(generated.connectedAreas.first.type, 'water');
      expect(generated.connectedAreas.first.cells.length, greaterThanOrEqualTo(2));

      final reparsed = LevelDefinition.fromJson(generated.toJson());
      expect(reparsed.id, generated.id);
      expect(reparsed.templateId, 'land');
      expect(reparsed.connectedAreas.length, 1);
      expect(reparsed.staticObstacles.length, generated.staticObstacles.length);
    });

    test('generates solvable sea level with reef/red obstacles', () {
      final generator = LevelGenerator(seed: 99);
      final generated = generator.generate(
        levelNumber: 6,
        templateId: 'sea',
        cols: 5,
        rows: 5,
        staticObstacleCount: 4,
        connectedAreaCount: 1,
        collectibleCount: 2,
      );

      expect(generated.templateId, 'sea');
      expect(generated.connectedAreas, isEmpty);
      expect(
        generated.staticObstacles.values.every(
          (o) => o.type == 'reef' || o.type == 'red' || o.type == 'yellowfish',
        ),
        isTrue,
      );
    });
  });

  group('Zombie moving obstacles', () {
    test('parses simplified zombie_fat (x1) and zombie_thin (x2) with auto sprite and axis', () {
      final level = LevelDefinition.fromJson({
        'id': 'zombie_test',
        'levelNumber': 1,
        'template': 'land',
        'grid': {'cols': 5, 'rows': 5},
        'start': {'x': 0, 'y': 4},
        'exit': {'x': 4, 'y': 0},
        'movingObstacles': [
          {'type': 'zombie_fat', 'x': 1, 'y': 1, 'direction': 'right'},
          {'type': 'zombie_thin', 'x': 3, 'y': 4, 'direction': 'up'},
          {'type': 'shark', 'x': 0, 'y': 2, 'direction': 'left'},
          {'type': 'fish', 'x': 4, 'y': 3, 'direction': 'down'},
        ],
      });

      expect(level.obstacles.length, 4);

      final fat = level.obstacles[0];
      expect(fat.speed, 1);
      expect(fat.isHorizontal, isTrue);
      expect(fat.direction, Direction.right);
      expect(fat.spriteAsset, 'assets/images/characteres/zombie_fat.png');

      final thin = level.obstacles[1];
      expect(thin.speed, 2);
      expect(thin.isHorizontal, isFalse);
      expect(thin.direction, Direction.up);
      expect(thin.spriteAsset, 'assets/images/characteres/zombie_thin.png');

      final shark = level.obstacles[2];
      expect(shark.speed, 1);
      expect(shark.isHorizontal, isTrue);
      expect(shark.direction, Direction.left);
      expect(shark.spriteAsset, 'assets/images/characteres/shark.png');

      final fish = level.obstacles[3];
      expect(fish.speed, 2);
      expect(fish.isHorizontal, isFalse);
      expect(fish.direction, Direction.down);
      expect(fish.spriteAsset, 'assets/images/characteres/fish.png');
    });

    test('bounces off board edges and static obstacles', () {
      final zombie = MovingObstacle(
        id: 'z1',
        name: 'Zombie Thin',
        emoji: '🧟',
        spriteAsset: 'assets/images/characteres/zombie_thin.png',
        x: 2,
        y: 2,
        direction: Direction.left,
        minCoord: 0,
        maxCoord: 4,
        isHorizontal: true,
        speed: 2,
        obstacleType: 'zombie_thin',
      );

      final blocked = {(1, 2)};
      // Left cell (1,2) is blocked -> bounces right to (3,2)
      zombie.stepSingle(cols: 5, rows: 5, blockedCells: blocked);
      expect((zombie.x, zombie.y), (3, 2));
      expect(zombie.direction, Direction.right);

      // Next step moves right to (4,2)
      zombie.stepSingle(cols: 5, rows: 5, blockedCells: blocked);
      expect((zombie.x, zombie.y), (4, 2));

      // Edge reached -> bounces left to (3,2)
      zombie.stepSingle(cols: 5, rows: 5, blockedCells: blocked);
      expect((zombie.x, zombie.y), (3, 2));
      expect(zombie.direction, Direction.left);
    });
  });

  group('Pickup action mechanics', () {
    test('collectible is only picked up when ActionType.pickup is used on its cell', () {
      TestWidgetsFlutterBinding.ensureInitialized();
      final vm = GameViewModel();
      final levelJson = json.encode({
        'id': 'pickup_test',
        'levelNumber': 1,
        'template': 'land',
        'grid': {'cols': 3, 'rows': 3},
        'start': {'x': 0, 'y': 2},
        'exit': {'x': 2, 'y': 2},
        'maxSteps': 6,
        'staticObstacles': [],
        'connectedAreas': [],
        'movingObstacles': [],
        'collectibles': [
          {'id': 'gift_1', 'type': 'gift', 'x': 1, 'y': 2, 'value': 50},
        ],
      });

      // Walking over the gift without ActionType.pickup does NOT collect it
      vm.loadLevelFromJsonString(levelJson);
      vm.addAction(ActionType.moveRight);
      vm.addAction(ActionType.moveRight);
      vm.executePlan();
      vm.onPlaybackCompleted();
      expect(vm.status, GamePlayStatus.victory);
      expect(vm.collectedGiftsCount, 0);
      expect(vm.gifts.first.isCollected, isFalse);

      // Using ActionType.pickup on the gift cell collects it
      vm.loadLevelFromJsonString(levelJson);
      vm.clearPlan();
      vm.addAction(ActionType.moveRight);
      vm.addAction(ActionType.pickup);
      vm.addAction(ActionType.moveRight);
      vm.executePlan();
      vm.onPlaybackStepEntered(1);
      expect(vm.collectedGiftsCount, 1);
      expect(vm.gifts.first.isCollected, isTrue);
      vm.onPlaybackCompleted();
      expect(vm.status, GamePlayStatus.victory);
      expect(vm.collectedGiftsCount, 1);
    });
  });

  group('Portals mechanics', () {
    test('pairs portals by color and resolves land/sea portal asset paths', () {
      final level = LevelDefinition.fromJson({
        'id': 'portal_pair_test',
        'levelNumber': 1,
        'template': 'land',
        'grid': {'cols': 5, 'rows': 5},
        'start': {'x': 0, 'y': 4},
        'exit': {'x': 4, 'y': 0},
        'specialTiles': [
          {'type': 'portal', 'color': 'red', 'x': 1, 'y': 4},
          {'type': 'portal', 'color': 'red', 'x': 3, 'y': 0},
          {'type': 'portal', 'color': 'green', 'x': 0, 'y': 2},
          {'type': 'portal', 'color': 'green', 'x': 4, 'y': 2},
        ],
      });

      expect(level.portals.length, 4);
      expect(level.portals[(1, 4)]?.linkedPos, (3, 0));
      expect(level.portals[(3, 0)]?.linkedPos, (1, 4));
      expect(level.portals[(0, 2)]?.linkedPos, (4, 2));
      expect(level.portals[(4, 2)]?.linkedPos, (0, 2));

      expect(
        LevelTemplates.land.portalAssetForColor('red'),
        'assets/images/tiles/portal_land_red.png',
      );
      expect(
        LevelTemplates.sea.portalAssetForColor('green'),
        'assets/images/tiles/portal_sea_green.png',
      );
    });

    test('teleports player automatically, does not re-teleport on wait, and teleports enemies', () {
      TestWidgetsFlutterBinding.ensureInitialized();
      final vm = GameViewModel();
      final levelJson = json.encode({
        'id': 'portal_play_test',
        'levelNumber': 1,
        'template': 'land',
        'grid': {'cols': 5, 'rows': 5},
        'start': {'x': 0, 'y': 4},
        'exit': {'x': 4, 'y': 0},
        'maxSteps': 6,
        'staticObstacles': [],
        'connectedAreas': [],
        'movingObstacles': [
          {'id': 'z_fat', 'type': 'zombie_fat', 'x': 0, 'y': 2, 'direction': 'right'},
        ],
        'collectibles': [],
        'specialTiles': [
          {'type': 'portal', 'color': 'red', 'x': 1, 'y': 4},
          {'type': 'portal', 'color': 'red', 'x': 3, 'y': 0},
          {'type': 'portal', 'color': 'green', 'x': 1, 'y': 2},
          {'type': 'portal', 'color': 'green', 'x': 4, 'y': 2},
        ],
      });

      vm.loadLevelFromJsonString(levelJson);
      // Step 0: moveRight -> enters red portal (1,4) -> teleports to (3,0)
      //         zombie_fat at (0,2) moves right -> enters green portal (1,2) -> teleports to (4,2)
      // Step 1: wait -> player stays at (3,0) without re-teleporting
      // Step 2: moveRight -> player reaches exit (4,0)
      vm.addAction(ActionType.moveRight);
      vm.addAction(ActionType.wait);
      vm.addAction(ActionType.moveRight);
      vm.executePlan();

      final playback = vm.activePlayback!;
      expect(playback.turns.length, 3);
      expect(playback.turns[0].playerTo, (1, 4));
      expect(playback.turns[0].playerTeleportTo, (3, 0));
      expect(playback.turns[0].playerFinalPos, (3, 0));

      // Zombie teleported via green portal on step 0
      final zombieTrackStep0 = playback.turns[0].obstacleTracks.first;
      expect(zombieTrackStep0.segments.first.to, (1, 2));
      expect(zombieTrackStep0.segments.first.teleportTo, (4, 2));
      expect(zombieTrackStep0.finalPos, (4, 2));

      // Wait on portal did not re-teleport player
      expect(playback.turns[1].playerFrom, (3, 0));
      expect(playback.turns[1].playerTeleportTo, isNull);
      expect(playback.turns[1].playerFinalPos, (3, 0));

      vm.onPlaybackCompleted();
      expect(vm.status, GamePlayStatus.victory);
    });
  });
}
