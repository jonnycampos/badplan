import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../models/level_template.dart';

/// Fondo atmosférico por plantilla: usa una imagen PNG si existe en assets,
/// y si no, dibuja un degradado rico con haces de luz superiores y burbujas (en `sea`).
class GameBackgroundLayer extends StatelessWidget {
  final GameUiTheme uiTheme;

  const GameBackgroundLayer({
    super.key,
    required this.uiTheme,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = _ProceduralGameBackground(uiTheme: uiTheme);

    if (uiTheme.backgroundAsset == null) {
      return fallback;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        fallback,
        Image.asset(
          uiTheme.backgroundAsset!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _ProceduralGameBackground extends StatelessWidget {
  final GameUiTheme uiTheme;

  const _ProceduralGameBackground({required this.uiTheme});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: uiTheme.backgroundGradient,
          stops: const [0.0, 0.35, 0.72, 1.0],
        ),
      ),
      child: CustomPaint(
        painter: _AtmospherePainter(
          rayColor: uiTheme.lightRayColor,
          showBubbles: uiTheme.showUnderwaterBubbles,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  final Color rayColor;
  final bool showBubbles;

  const _AtmospherePainter({
    required this.rayColor,
    required this.showBubbles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Haces de luz suaves desde la parte superior central
    final centerTop = Offset(size.width * 0.5, -size.height * 0.08);
    final rays = [
      (size.width * 0.05, size.width * 0.28, 0.10),
      (size.width * 0.30, size.width * 0.52, 0.14),
      (size.width * 0.55, size.width * 0.78, 0.12),
      (size.width * 0.78, size.width * 0.96, 0.08),
    ];

    for (final (leftX, rightX, alpha) in rays) {
      final path = Path()
        ..moveTo(centerTop.dx, centerTop.dy)
        ..lineTo(leftX, size.height * 0.62)
        ..lineTo(rightX, size.height * 0.62)
        ..close();

      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            rayColor.withValues(alpha: alpha),
            rayColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.62));

      canvas.drawPath(path, paint);
    }

    // Resplandor superior
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -1.0),
        radius: 0.9,
        colors: [
          rayColor.withValues(alpha: 0.25),
          rayColor.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, glowPaint);

    if (showBubbles) {
      const bubbles = [
        (0.08, 0.14, 7.0),
        (0.11, 0.19, 3.5),
        (0.87, 0.12, 6.0),
        (0.90, 0.17, 4.0),
        (0.06, 0.42, 4.5),
        (0.93, 0.46, 5.5),
        (0.14, 0.76, 5.0),
        (0.84, 0.74, 6.5),
        (0.18, 0.88, 4.0),
        (0.78, 0.86, 3.5),
      ];
      final strokePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      final fillPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.07)
        ..style = PaintingStyle.fill;

      for (final (fx, fy, radius) in bubbles) {
        final center = Offset(size.width * fx, size.height * fy);
        canvas.drawCircle(center, radius, fillPaint);
        canvas.drawCircle(center, radius, strokePaint);
        canvas.drawCircle(
          center + Offset(-radius * 0.3, -radius * 0.3),
          radius * 0.22,
          Paint()..color = Colors.white.withValues(alpha: 0.45),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter oldDelegate) {
    return oldDelegate.rayColor != rayColor ||
        oldDelegate.showBubbles != showBubbles;
  }
}

/// Marco metálico biselado con remaches en las 4 esquinas que envuelve el tablero de juego.
class GameBoardFrame extends StatelessWidget {
  final GameUiTheme uiTheme;
  final Widget child;

  const GameBoardFrame({
    super.key,
    required this.uiTheme,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [uiTheme.frameTop, uiTheme.frameBottom],
        ),
        border: Border.all(color: uiTheme.frameBorderDark, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: uiTheme.frameHighlight.withValues(alpha: 0.22),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Brillo interior superior del bisel
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(
                    color: uiTheme.frameHighlight.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),

          // Contenido interior (tablero)
          Padding(
            padding: const EdgeInsets.all(11),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: uiTheme.frameBorderDark.withValues(alpha: 0.85),
                  width: 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: child,
              ),
            ),
          ),

          // Remaches en las 4 esquinas
          Positioned(top: 6, left: 6, child: _buildRivet()),
          Positioned(top: 6, right: 6, child: _buildRivet()),
          Positioned(bottom: 6, left: 6, child: _buildRivet()),
          Positioned(bottom: 6, right: 6, child: _buildRivet()),
        ],
      ),
    );
  }

  Widget _buildRivet() {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            Colors.white.withValues(alpha: 0.85),
            uiTheme.rivetColor,
            uiTheme.frameBorderDark,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
    );
  }
}

/// Botón 3D glossy estilo casual-game con efecto de hundimiento al pulsar.
class GameBevelButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Color topColor;
  final Color bottomColor;
  final Color borderLightColor;
  final Color borderDarkColor;
  final Color? glowColor;
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const GameBevelButton({
    super.key,
    required this.child,
    required this.onPressed,
    required this.topColor,
    required this.bottomColor,
    required this.borderLightColor,
    required this.borderDarkColor,
    this.glowColor,
    this.width,
    this.height = 50,
    this.borderRadius = 14,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<GameBevelButton> createState() => _GameBevelButtonState();
}

class _GameBevelButtonState extends State<GameBevelButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;

    return GestureDetector(
      onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: isEnabled ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: isEnabled ? () => setState(() => _isPressed = false) : null,
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _isPressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: AnimatedOpacity(
          opacity: isEnabled ? 1.0 : 0.45,
          duration: const Duration(milliseconds: 150),
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [widget.topColor, widget.bottomColor],
              ),
              border: Border.all(color: widget.borderDarkColor, width: 2),
              boxShadow: [
                BoxShadow(
                  color: widget.borderDarkColor.withValues(alpha: 0.85),
                  offset: Offset(0, _isPressed ? 1.5 : 4),
                  blurRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  offset: const Offset(0, 6),
                  blurRadius: 8,
                ),
                if (widget.glowColor != null && isEnabled)
                  BoxShadow(
                    color: widget.glowColor!.withValues(alpha: 0.45),
                    blurRadius: 14,
                    spreadRadius: 1,
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.borderRadius - 2),
              child: Stack(
                children: [
                  // Borde interior brillante
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(widget.borderRadius - 3),
                        border: Border.all(
                          color: widget.borderLightColor.withValues(alpha: 0.65),
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  // Reflejo glossy superior
                  Positioned(
                    top: 2,
                    left: 6,
                    right: 6,
                    height: widget.height * 0.38,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(widget.borderRadius),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.38),
                            Colors.white.withValues(alpha: 0.02),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Contenido centrado
                  Padding(
                    padding: widget.padding,
                    child: Center(child: widget.child),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cápsula HUD con efecto 3D brillante (usada para "Nivel X" y "Regalos: X / Y").
class GamePillBadge extends StatelessWidget {
  final Color topColor;
  final Color bottomColor;
  final Color borderLightColor;
  final Color borderDarkColor;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GamePillBadge({
    super.key,
    required this.topColor,
    required this.bottomColor,
    required this.borderLightColor,
    required this.borderDarkColor,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, bottomColor],
        ),
        border: Border.all(color: borderDarkColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: borderDarkColor.withValues(alpha: 0.7),
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            offset: const Offset(0, 5),
            blurRadius: 8,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                margin: const EdgeInsets.all(1.2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: borderLightColor.withValues(alpha: 0.6),
                    width: 1.2,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 2,
              left: 8,
              right: 8,
              height: 14,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.35),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: padding,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// Icono vectorial blanco nítido con sombra suave para cada [ActionType].
class GameActionIcon extends StatelessWidget {
  final ActionType action;
  final double size;
  final Color color;

  const GameActionIcon({
    super.key,
    required this.action,
    this.size = 26,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    if (action == ActionType.wait) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _StopSignIconPainter(color: color),
        ),
      );
    }

    if (action == ActionType.pickup) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _ClosedFistIconPainter(color: color),
        ),
      );
    }

    final IconData iconData;
    switch (action) {
      case ActionType.moveUp:
        iconData = Icons.arrow_upward_rounded;
        break;
      case ActionType.moveDown:
        iconData = Icons.arrow_downward_rounded;
        break;
      case ActionType.moveLeft:
        iconData = Icons.arrow_back_rounded;
        break;
      case ActionType.moveRight:
        iconData = Icons.arrow_forward_rounded;
        break;
      case ActionType.jump:
        iconData = Icons.keyboard_double_arrow_up_rounded;
        break;
      case ActionType.wait:
      case ActionType.pickup:
        iconData = Icons.circle;
        break;
    }

    return Icon(
      iconData,
      size: size,
      color: color,
      shadows: [
        Shadow(
          color: Colors.black.withValues(alpha: 0.45),
          offset: const Offset(0, 2),
          blurRadius: 3,
        ),
      ],
    );
  }
}

/// Señal octogonal de STOP vectorial con sombra suave para [ActionType.wait].
class _StopSignIconPainter extends CustomPainter {
  final Color color;

  const _StopSignIconPainter({required this.color});

  Path _buildOctagon(Rect rect) {
    final c = rect.width * 0.29;
    return Path()
      ..moveTo(rect.left + c, rect.top)
      ..lineTo(rect.right - c, rect.top)
      ..lineTo(rect.right, rect.top + c)
      ..lineTo(rect.right, rect.bottom - c)
      ..lineTo(rect.right - c, rect.bottom)
      ..lineTo(rect.left + c, rect.bottom)
      ..lineTo(rect.left, rect.bottom - c)
      ..lineTo(rect.left, rect.top + c)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pad = size.width * 0.10;
    final rect = Rect.fromLTWH(pad, pad, size.width - pad * 2, size.height - pad * 2);
    final octPath = _buildOctagon(rect);

    // Sombra
    canvas.save();
    canvas.translate(0, 1.8);
    canvas.drawPath(
      octPath,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.11
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );
    canvas.restore();

    // Contorno octogonal de señal STOP
    canvas.drawPath(
      octPath,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.11
        ..strokeJoin = StrokeJoin.round,
    );

    // Barra horizontal de detención (señal de prohibido el paso / STOP)
    final barW = rect.width * 0.56;
    final barH = size.height * 0.15;
    final barRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: rect.center, width: barW, height: barH),
      Radius.circular(barH * 0.45),
    );
    canvas.drawRRect(
      barRect.shift(const Offset(0, 1.5)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
    );
    canvas.drawRRect(barRect, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _StopSignIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Icono vectorial de puño cerrado (agarre) con sombra suave para [ActionType.pickup].
class _ClosedFistIconPainter extends CustomPainter {
  final Color color;

  const _ClosedFistIconPainter({required this.color});

  void _drawFist(Canvas canvas, Size size, Paint fillPaint, Paint creasePaint) {
    final w = size.width;
    final h = size.height;

    // 4 dedos cerrados en la parte superior
    final fingerWidth = w * 0.165;
    final fingerHeight = h * 0.34;
    final startX = w * 0.17;
    final fingerTopOffsets = [h * 0.18, h * 0.13, h * 0.15, h * 0.21];

    for (int i = 0; i < 4; i++) {
      final fx = startX + i * (fingerWidth * 0.98);
      final fy = fingerTopOffsets[i];
      final fingerRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(fx, fy, fingerWidth, fingerHeight),
        Radius.circular(fingerWidth * 0.48),
      );
      canvas.drawRRect(fingerRect, fillPaint);
      canvas.drawRRect(fingerRect, creasePaint);
    }

    // Cuerpo de la palma cerrada y muñeca
    final palmRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.18, h * 0.42, w * 0.64, h * 0.36),
      topLeft: Radius.circular(w * 0.08),
      topRight: Radius.circular(w * 0.12),
      bottomLeft: Radius.circular(w * 0.22),
      bottomRight: Radius.circular(w * 0.22),
    );
    canvas.drawRRect(palmRect, fillPaint);

    // Base de la muñeca
    final wristRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.31, h * 0.72, w * 0.38, h * 0.16),
      Radius.circular(w * 0.07),
    );
    canvas.drawRRect(wristRect, fillPaint);

    // Pulgar cruzado por delante cerrando el puño
    final thumbRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.44, w * 0.44, h * 0.17),
      Radius.circular(h * 0.085),
    );
    canvas.drawRRect(thumbRect, fillPaint);
    canvas.drawRRect(thumbRect, creasePaint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final shadowFill = Paint()
      ..color = Colors.black.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8);
    final noStroke = Paint()
      ..color = Colors.transparent
      ..style = PaintingStyle.stroke;

    canvas.save();
    canvas.translate(0, 1.8);
    _drawFist(canvas, size, shadowFill, noStroke);
    canvas.restore();

    final fillPaint = Paint()..color = color;
    final creasePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045;

    _drawFist(canvas, size, fillPaint, creasePaint);
  }

  @override
  bool shouldRepaint(covariant _ClosedFistIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Renderiza cualquier tipo de coleccionable (`gift`, `coin`, `diamond`, `pearl`, `chest`, etc.)
/// tanto en el tablero como en la barra dorada superior.
/// Soporta añadir assets PNG propios en [assetByType] manteniendo fallback automático.
class CollectibleIconWidget extends StatelessWidget {
  final String type;
  final double size;

  const CollectibleIconWidget({
    super.key,
    required this.type,
    this.size = 22,
  });

  /// Registro opcional de imágenes PNG para coleccionables (ej: `'coin': 'assets/images/collectibles/coin.png'`).
  static const Map<String, String> assetByType = {};

  static String emojiForType(String type) {
    switch (type.toLowerCase().trim()) {
      case 'coin':
      case 'moneda':
        return '🪙';
      case 'diamond':
      case 'diamante':
      case 'gem':
        return '💎';
      case 'pearl':
      case 'perla':
        return '🦪';
      case 'chest':
      case 'cofre':
        return '🧰';
      case 'star':
      case 'estrella':
        return '⭐';
      case 'key':
      case 'llave':
        return '🔑';
      case 'medkit':
        return '🩹';
      case 'gift':
      case 'regalo':
      default:
        return '🎁';
    }
  }

  @override
  Widget build(BuildContext context) {
    final normalized = type.toLowerCase().trim();
    final assetPath = assetByType[normalized];

    if (assetPath != null) {
      return Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Text(
          emojiForType(normalized),
          style: TextStyle(fontSize: size * 0.85),
        ),
      );
    }

    return Text(
      emojiForType(normalized),
      style: TextStyle(fontSize: size * 0.85),
    );
  }
}
