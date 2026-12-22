import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../models/level_template.dart';
import '../view_models/game_view_model.dart';
import '../constants/game_colors.dart';
import 'game_ui_components.dart';
import 'player_sprite_widget.dart';

class GameBoardWidget extends StatefulWidget {
  final GameViewModel viewModel;

  const GameBoardWidget({
    super.key,
    required this.viewModel,
  });

  @override
  State<GameBoardWidget> createState() => _GameBoardWidgetState();
}

class _GameBoardWidgetState extends State<GameBoardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _playbackController;
  int? _lastPlaybackToken;
  int _lastReportedStep = -1;

  @override
  void initState() {
    super.initState();
    _playbackController = AnimationController(
      vsync: this,
      duration: GameViewModel.stepDuration,
    )
      ..addListener(_handlePlaybackTick)
      ..addStatusListener(_handleAnimationStatus);

    _syncPlaybackAnimation();
  }

  @override
  void didUpdateWidget(covariant GameBoardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPlaybackAnimation();
  }

  void _syncPlaybackAnimation() {
    final playback = widget.viewModel.activePlayback;
    if (playback == null) {
      _lastPlaybackToken = null;
      _lastReportedStep = -1;
      if (_playbackController.isAnimating || _playbackController.value != 0.0) {
        _playbackController.stop();
        _playbackController.value = 0.0;
      }
      return;
    }

    if (playback.token != _lastPlaybackToken) {
      _lastPlaybackToken = playback.token;
      _lastReportedStep = 0;
      _playbackController.stop();
      _playbackController.value = 0.0;
      final totalMs =
          (GameViewModel.stepDuration.inMilliseconds * playback.totalUnits).round();
      _playbackController.duration = Duration(milliseconds: math.max(1, totalMs));
      _playbackController.forward(from: 0.0);
    }
  }

  void _handlePlaybackTick() {
    final playback = widget.viewModel.activePlayback;
    if (playback == null || playback.turns.isEmpty) return;

    final continuous = _playbackController.value * playback.totalUnits;
    final currentStep = continuous.floor().clamp(0, playback.turns.length - 1);
    if (currentStep != _lastReportedStep) {
      _lastReportedStep = currentStep;
      widget.viewModel.onPlaybackStepEntered(currentStep);
    }
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        widget.viewModel.activePlayback != null) {
      widget.viewModel.onPlaybackCompleted();
    }
  }

  @override
  void dispose() {
    _playbackController.removeListener(_handlePlaybackTick);
    _playbackController.removeStatusListener(_handleAnimationStatus);
    _playbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final cols = viewModel.cols;
    final rows = viewModel.rows;
    final template = viewModel.currentTemplate;

    // Espacio que ocupa GameBoardFrame (margin + bordes + padding)
    const double frameHorizontalOverhead = 60.0;
    const double frameVerticalOverhead = 44.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availW = math.max(0.0, constraints.maxWidth - frameHorizontalOverhead);
        final availH = math.max(0.0, constraints.maxHeight - frameVerticalOverhead);
        final tileSize = math.min(availW / cols, availH / rows);
        final boardWidth = tileSize * cols;
        final boardHeight = tileSize * rows;

        return Center(
          child: GameBoardFrame(
            uiTheme: template.uiTheme,
            child: SizedBox(
              width: boardWidth,
              height: boardHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Capa base aislada en RepaintBoundary para no repintar durante los 60fps
                  RepaintBoundary(
                    child: GridView.builder(
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 0,
                        mainAxisSpacing: 0,
                      ),
                      itemCount: cols * rows,
                      itemBuilder: (context, index) {
                        final x = index % cols;
                        final y = index ~/ cols;
                        return _buildStaticTile(x, y, template);
                      },
                    ),
                  ),

                  // Capa de coleccionables (solo se actualiza al recoger un regalo)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ValueListenableBuilder<int>(
                        valueListenable: viewModel.collectedGiftsNotifier,
                        builder: (context, _, __) {
                          return Stack(
                            children: [
                              for (final gift in viewModel.gifts)
                                if (!gift.isCollected)
                                  Positioned(
                                    left: gift.x * tileSize,
                                    top: gift.y * tileSize,
                                    width: tileSize,
                                    height: tileSize,
                                    child: Center(
                                      child: CollectibleIconWidget(
                                        type: gift.type,
                                        size: tileSize * 0.56,
                                      ),
                                    ),
                                  ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  // Capa de entidades animadas aislada en RepaintBoundary a 60fps reales
                  Positioned.fill(
                    child: IgnorePointer(
                      child: RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: _playbackController,
                          builder: (context, _) {
                            final playback = viewModel.activePlayback;
                            TurnAnimationState? turn;
                            double localT = 0.0;
                            double continuousProgress = 0.0;

                            if (playback != null && playback.turns.isNotEmpty) {
                              continuousProgress =
                                  _playbackController.value * playback.totalUnits;
                              final turnIndex = continuousProgress
                                  .floor()
                                  .clamp(0, playback.turns.length - 1);
                              turn = playback.turns[turnIndex];
                              localT =
                                  (continuousProgress - turnIndex).clamp(0.0, 1.0);
                            }

                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ..._buildObstacleEntities(
                                  viewModel: viewModel,
                                  turn: turn,
                                  localT: localT,
                                  continuousProgress: continuousProgress,
                                  tileWidth: tileSize,
                                  tileHeight: tileSize,
                                ),
                                _buildPlayerEntity(
                                  viewModel: viewModel,
                                  template: template,
                                  turn: turn,
                                  localT: localT,
                                  continuousProgress: continuousProgress,
                                  tileWidth: tileSize,
                                  tileHeight: tileSize,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Interpola un tramo de movimiento con efecto de teletransporte si termina en un portal:
  /// camina hasta el portal (0..0.72), se encoge al entrar (0.72..0.86) y reaparece en el portal destino (0.86..1.0).
  (double x, double y, double scale) _interpolateWithTeleport(
    (int, int) from,
    (int, int) to,
    (int, int)? teleportTo,
    double t,
  ) {
    if (teleportTo == null) {
      return (
        lerpDouble(from.$1, to.$1, t)!,
        lerpDouble(from.$2, to.$2, t)!,
        1.0,
      );
    }

    if (t < 0.72) {
      final walkT = (t / 0.72).clamp(0.0, 1.0);
      return (
        lerpDouble(from.$1, to.$1, walkT)!,
        lerpDouble(from.$2, to.$2, walkT)!,
        1.0,
      );
    } else if (t < 0.86) {
      final shrinkT = ((t - 0.72) / 0.14).clamp(0.0, 1.0);
      return (
        to.$1.toDouble(),
        to.$2.toDouble(),
        (1.0 - shrinkT).clamp(0.05, 1.0),
      );
    } else {
      final popT = ((t - 0.86) / 0.14).clamp(0.0, 1.0);
      return (
        teleportTo.$1.toDouble(),
        teleportTo.$2.toDouble(),
        popT.clamp(0.05, 1.0),
      );
    }
  }

  List<Widget> _buildObstacleEntities({
    required GameViewModel viewModel,
    required TurnAnimationState? turn,
    required double localT,
    required double continuousProgress,
    required double tileWidth,
    required double tileHeight,
  }) {
    final widgets = <Widget>[];

    if (turn != null) {
      for (final track in turn.obstacleTracks) {
        final segmentCount = track.segments.length;
        double x = 0;
        double y = 0;
        double scale = 1.0;
        Direction dir = Direction.right;
        int frameIndex = 0;

        if (segmentCount > 0) {
          final scaled = localT * segmentCount;
          final segIndex = scaled.floor().clamp(0, segmentCount - 1);
          final segT = (scaled - segIndex).clamp(0.0, 1.0);
          final seg = track.segments[segIndex];

          final interp = _interpolateWithTeleport(
            seg.from,
            seg.to,
            seg.teleportTo,
            segT,
          );
          x = interp.$1;
          y = interp.$2;
          scale = interp.$3;
          dir = seg.direction;
          final moved = seg.from != seg.to;
          final framesPerUnit = track.speed >= 2 ? 6 : 4;
          frameIndex = moved ? (continuousProgress * framesPerUnit).floor() % 4 : 0;
        }

        widgets.add(
          _buildSpriteOrEmojiBox(
            key: ValueKey('obstacle_${track.id}'),
            x: x,
            y: y,
            scale: scale,
            tileWidth: tileWidth,
            tileHeight: tileHeight,
            spriteAsset: track.spriteAsset,
            emoji: track.emoji,
            direction: dir,
            frameIndex: frameIndex,
          ),
        );
      }
    } else {
      for (final obs in viewModel.obstacles) {
        widgets.add(
          _buildSpriteOrEmojiBox(
            key: ValueKey('obstacle_${obs.id}'),
            x: obs.x.toDouble(),
            y: obs.y.toDouble(),
            tileWidth: tileWidth,
            tileHeight: tileHeight,
            spriteAsset: obs.spriteAsset,
            emoji: obs.emoji,
            direction: obs.direction,
            frameIndex: 0,
          ),
        );
      }
    }

    return widgets;
  }

  Widget _buildPlayerEntity({
    required GameViewModel viewModel,
    required LevelTemplate template,
    required TurnAnimationState? turn,
    required double localT,
    required double continuousProgress,
    required double tileWidth,
    required double tileHeight,
  }) {
    final double x;
    final double y;
    final double scale;
    final Direction dir;
    final int frameIndex;
    final double jumpProgress;

    if (turn != null) {
      final interp = _interpolateWithTeleport(
        turn.playerFrom,
        turn.playerTo,
        turn.playerTeleportTo,
        localT,
      );
      x = interp.$1;
      y = interp.$2;
      scale = interp.$3;
      dir = turn.playerDirection;
      frameIndex = turn.playerMoved ? (continuousProgress * 4).floor() % 4 : 0;
      jumpProgress = turn.playerJumped ? localT : 0.0;
    } else {
      x = viewModel.playerX.toDouble();
      y = viewModel.playerY.toDouble();
      scale = 1.0;
      dir = viewModel.playerDirection;
      frameIndex = 0;
      jumpProgress = 0.0;
    }

    return _buildSpriteOrEmojiBox(
      key: const ValueKey('main_player'),
      x: x,
      y: y,
      scale: scale,
      tileWidth: tileWidth,
      tileHeight: tileHeight,
      spriteAsset: template.playerSpriteAsset,
      emoji: '🤖',
      direction: dir,
      frameIndex: frameIndex,
      jumpProgress: jumpProgress,
    );
  }

  Widget _buildSpriteOrEmojiBox({
    required Key key,
    required double x,
    required double y,
    double scale = 1.0,
    required double tileWidth,
    required double tileHeight,
    required String? spriteAsset,
    required String emoji,
    required Direction direction,
    required int frameIndex,
    double jumpProgress = 0.0,
  }) {
    Widget content = SizedBox(
      width: tileWidth,
      height: tileHeight,
      child: spriteAsset != null
          ? Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  bottom: tileHeight * 0.08,
                  child: Container(
                    width: tileWidth * 0.52,
                    height: tileHeight * 0.16,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(tileWidth),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(tileWidth * 0.06),
                  child: PlayerSpriteWidget(
                    assetPath: spriteAsset,
                    direction: direction,
                    frameIndex: frameIndex,
                    jumpProgress: jumpProgress,
                  ),
                ),
              ],
            )
          : Center(
              child: Text(
                emoji,
                style: TextStyle(fontSize: tileWidth * 0.5),
              ),
            ),
    );

    if (scale != 1.0) {
      content = Transform.scale(scale: scale, child: content);
    }

    return Transform.translate(
      key: key,
      offset: Offset(x * tileWidth, y * tileHeight),
      child: content,
    );
  }

  Widget _buildStaticTile(int x, int y, LevelTemplate template) {
    final viewModel = widget.viewModel;
    final staticObstacle = viewModel.staticObstacles[(x, y)];
    final portal = viewModel.portals[(x, y)];
    final isExit = (viewModel.exitPos.$1 == x && viewModel.exitPos.$2 == y);

    final Color tileBgColor = (x + y) % 2 == 0 ? bgTile : bgTileAlternate;
    final List<Widget> tileLayers = [];

    final replacesBase =
        staticObstacle != null && template.replacesBaseTile(staticObstacle.type);

    // Capa 1: Base transitable (floor.png / sea.png) o tile completo de área conectada (floor_water_*.png)
    if (replacesBase) {
      final connectedAsset = template.assetForObstacle(
        staticObstacle.type,
        variant: staticObstacle.variant,
      );
      if (connectedAsset != null) {
        tileLayers.add(
          Positioned.fill(
            child: Image.asset(
              connectedAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: tileWater,
                alignment: Alignment.center,
                child: const Text('🌊', style: TextStyle(fontSize: 22)),
              ),
            ),
          ),
        );
      }
    } else {
      tileLayers.add(
        Positioned.fill(
          child: Image.asset(
            template.walkableAsset,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
      );
    }

    // Capa 2: Obstáculo estático con fondo transparente sobre la casilla transitable
    if (staticObstacle != null && !replacesBase) {
      final obstacleAsset = template.assetForObstacle(
        staticObstacle.type,
        variant: staticObstacle.variant,
      );
      if (obstacleAsset != null) {
        tileLayers.add(
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(2.0),
              child: Image.asset(
                obstacleAsset,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Center(
                  child: Text('🚧', style: TextStyle(fontSize: 22)),
                ),
              ),
            ),
          ),
        );
      } else {
        tileLayers.add(const Center(child: Text('🚧', style: TextStyle(fontSize: 22))));
      }
    }

    // Capa 2b: Portal emparejado por color sobre la casilla transitable
    if (portal != null) {
      final portalAsset = template.portalAssetForColor(portal.color);
      tileLayers.add(
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(2.0),
            child: Image.asset(
              portalAsset,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => _buildPortalFallback(portal.color),
            ),
          ),
        ),
      );
    }

    // Capa 3: Salida con fondo transparente sobre la casilla transitable (van.png / boat.png)
    if (isExit) {
      tileLayers.add(
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(2.0),
            child: Image.asset(
              template.exitAsset,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Center(
                child: Text('🚪', style: TextStyle(fontSize: 24)),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: tileBgColor,
        border: Border.all(color: Colors.white.withValues(alpha: 0.04), width: 0.5),
      ),
      child: Stack(
        children: tileLayers,
      ),
    );
  }

  Widget _buildPortalFallback(String colorName) {
    final Color portalColor;
    switch (colorName.toLowerCase().trim()) {
      case 'green':
      case 'verde':
        portalColor = const Color(0xFF00E676);
        break;
      case 'blue':
      case 'azul':
        portalColor = const Color(0xFF2979FF);
        break;
      case 'purple':
      case 'morado':
        portalColor = const Color(0xFFD500F9);
        break;
      case 'yellow':
      case 'amarillo':
        portalColor = const Color(0xFFFFD600);
        break;
      case 'red':
      case 'rojo':
      default:
        portalColor = const Color(0xFFFF1744);
        break;
    }

    return Center(
      child: Container(
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              Colors.white,
              portalColor,
              portalColor.withValues(alpha: 0.15),
            ],
            stops: const [0.15, 0.65, 1.0],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 2),
          boxShadow: [
            BoxShadow(
              color: portalColor.withValues(alpha: 0.75),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }
}
