import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_models.dart';

/// Renderiza un personaje a partir de un spritesheet 4x4 sincronizado con el progreso del turno:
/// - Fila 0: abajo (`Direction.down`)
/// - Fila 1: arriba (`Direction.up`)
/// - Fila 2: izquierda (`Direction.left`)
/// - Fila 3: derecha (`Direction.right`)
class PlayerSpriteWidget extends StatefulWidget {
  final String assetPath;
  final Direction direction;
  final int frameIndex;
  final double jumpProgress;
  final int columns;
  final int rows;

  const PlayerSpriteWidget({
    super.key,
    required this.assetPath,
    required this.direction,
    this.frameIndex = 0,
    this.jumpProgress = 0.0,
    this.columns = 4,
    this.rows = 4,
  });

  @override
  State<PlayerSpriteWidget> createState() => _PlayerSpriteWidgetState();
}

class _PlayerSpriteWidgetState extends State<PlayerSpriteWidget> {
  static final Map<String, ui.Image> _imageCache = {};

  ui.Image? _spriteSheet;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _spriteSheet = _imageCache[widget.assetPath];
    if (_spriteSheet == null) {
      _loadSpriteSheet(widget.assetPath);
    }
  }

  @override
  void didUpdateWidget(covariant PlayerSpriteWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _spriteSheet = _imageCache[widget.assetPath];
      if (_spriteSheet == null) {
        _loadSpriteSheet(widget.assetPath);
      }
    }
  }

  Future<void> _loadSpriteSheet(String path) async {
    final cached = _imageCache[path];
    if (cached != null) {
      if (mounted) {
        setState(() {
          _spriteSheet = cached;
          _loadFailed = false;
        });
      }
      return;
    }

    try {
      final data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      _imageCache[path] = frame.image;
      if (mounted) {
        setState(() {
          _spriteSheet = frame.image;
          _loadFailed = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadFailed = true;
        });
      }
    }
  }

  int _rowForDirection(Direction direction) {
    switch (direction) {
      case Direction.down:
        return 0;
      case Direction.up:
        return 1;
      case Direction.left:
        return 2;
      case Direction.right:
        return 3;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadFailed || _spriteSheet == null) {
      return const Center(
        child: Text('🤖', style: TextStyle(fontSize: 24)),
      );
    }

    final int frameCol = widget.frameIndex % widget.columns;
    final int frameRow = _rowForDirection(widget.direction);

    Widget sprite = CustomPaint(
      painter: _SpriteFramePainter(
        image: _spriteSheet!,
        col: frameCol,
        row: frameRow,
        totalCols: widget.columns,
        totalRows: widget.rows,
      ),
      size: Size.infinite,
    );

    if (widget.jumpProgress > 0.0 && widget.jumpProgress < 1.0) {
      final double jumpArc = math.sin(widget.jumpProgress * math.pi);
      final double translateY = -jumpArc * 18.0;
      final double scale = 1.0 + (jumpArc * 0.18);
      sprite = Transform.translate(
        offset: Offset(0, translateY),
        child: Transform.scale(
          scale: scale,
          child: sprite,
        ),
      );
    }

    return sprite;
  }
}

class _SpriteFramePainter extends CustomPainter {
  final ui.Image image;
  final int col;
  final int row;
  final int totalCols;
  final int totalRows;

  const _SpriteFramePainter({
    required this.image,
    required this.col,
    required this.row,
    required this.totalCols,
    required this.totalRows,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double frameWidth = image.width / totalCols;
    final double frameHeight = image.height / totalRows;

    final Rect srcRect = Rect.fromLTWH(
      col * frameWidth,
      row * frameHeight,
      frameWidth,
      frameHeight,
    );

    // Mantener proporción (BoxFit.contain) centrado dentro de la casilla
    final FittedSizes fitted = applyBoxFit(
      BoxFit.contain,
      Size(frameWidth, frameHeight),
      size,
    );
    final Rect dstRect = Alignment.center.inscribe(
      fitted.destination,
      Offset.zero & size,
    );

    final Paint paint = Paint()..filterQuality = FilterQuality.medium;
    canvas.drawImageRect(image, srcRect, dstRect, paint);
  }

  @override
  bool shouldRepaint(covariant _SpriteFramePainter oldDelegate) {
    return oldDelegate.image != image ||
        oldDelegate.col != col ||
        oldDelegate.row != row;
  }
}
