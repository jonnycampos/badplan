import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/game_view_model.dart';
import '../models/game_models.dart';
import '../models/level_template.dart';
import '../widgets/game_board_widget.dart';
import '../widgets/action_timeline_widget.dart';
import '../widgets/command_palette_widget.dart';
import '../widgets/game_ui_components.dart';
import '../l10n/app_localizations.dart';

class GamePlayScreen extends StatelessWidget {
  const GamePlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameViewModel(),
      child: const _GamePlayView(),
    );
  }
}

class _GamePlayView extends StatelessWidget {
  const _GamePlayView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GameViewModel>();
    final l10n = AppLocalizations.of(context)!;
    final uiTheme = viewModel.currentTemplate.uiTheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo atmosférico aislado en RepaintBoundary para no re-rasterizar durante la animación
          RepaintBoundary(
            child: GameBackgroundLayer(uiTheme: uiTheme),
          ),

          // Contenido principal centrado con ancho máximo cómodo para Web/Desktop y Mobile
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  children: [
                    // Cabecera HUD (Nivel, Regalos, Reintentar)
                    _buildHudHeader(context, viewModel, l10n, uiTheme),

                    // Tablero de Juego (sin tocar la lógica de movimiento)
                    Expanded(
                      child: Center(
                        child: GameBoardWidget(viewModel: viewModel),
                      ),
                    ),

                    // Barra de planificación con slots translúcidos
                    ActionTimelineWidget(viewModel: viewModel),

                    // Paleta de comandos 3D y botón Ejecutar Plan
                    CommandPaletteWidget(viewModel: viewModel),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),

          // Modal de Victoria
          if (viewModel.status == GamePlayStatus.victory)
            _buildResultOverlay(
              context,
              uiTheme: uiTheme,
              title: l10n.gameVictoryTitle,
              message: l10n.gameVictoryMessage,
              accentTop: const Color(0xFF4AE89C),
              accentBottom: const Color(0xFF159E63),
              accentBorder: const Color(0xFF0A4D30),
              accentHighlight: const Color(0xFFB5FFDC),
              emoji: '🎉',
              buttonText: l10n.gameNextLevel,
              onPressed: () => viewModel.nextLevel(),
            ),

          // Modal de Derrota (¡Bad Plan!)
          if (viewModel.status == GamePlayStatus.defeat)
            _buildResultOverlay(
              context,
              uiTheme: uiTheme,
              title: l10n.gameDefeatTitle,
              message: _getDefeatMessage(context, viewModel.defeatReason),
              accentTop: const Color(0xFFF06060),
              accentBottom: const Color(0xFFB82525),
              accentBorder: const Color(0xFF5A0F0F),
              accentHighlight: const Color(0xFFFFB8B8),
              emoji: '💥',
              buttonText: l10n.gameRetry,
              onPressed: () => viewModel.retryLevel(),
            ),
        ],
      ),
    );
  }

  Widget _buildHudHeader(
    BuildContext context,
    GameViewModel viewModel,
    AppLocalizations l10n,
    GameUiTheme uiTheme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Badge "Nivel X"
          GamePillBadge(
            topColor: uiTheme.buttonTop,
            bottomColor: uiTheme.buttonBottom,
            borderLightColor: uiTheme.buttonBorderLight,
            borderDarkColor: uiTheme.buttonBorderDark,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              l10n.gameLevel(viewModel.currentLevelNumber),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
                shadows: [
                  Shadow(
                    color: Colors.black54,
                    offset: Offset(0, 1.5),
                    blurRadius: 3,
                  ),
                ],
              ),
            ),
          ),

          // Badge dorado con los coleccionables del nivel (soporta cualquier tipo y cantidad)
          if (viewModel.gifts.isNotEmpty) ...[
            const SizedBox(width: 10),
            Flexible(
              child: GamePillBadge(
                topColor: const Color(0xFFFFD659),
                bottomColor: const Color(0xFFD6820D),
                borderLightColor: const Color(0xFFFFF2B2),
                borderDarkColor: const Color(0xFF703B00),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: ValueListenableBuilder<int>(
                  valueListenable: viewModel.collectedGiftsNotifier,
                  builder: (context, _, __) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final item in viewModel.gifts)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: AnimatedScale(
                                scale: item.isCollected ? 1.12 : 0.9,
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutBack,
                                child: AnimatedOpacity(
                                  opacity: item.isCollected ? 1.0 : 0.25,
                                  duration: const Duration(milliseconds: 200),
                                  child: CollectibleIconWidget(
                                    type: item.type,
                                    size: 23,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getDefeatMessage(BuildContext context, DefeatReason? reason) {
    final l10n = AppLocalizations.of(context)!;
    switch (reason) {
      case DefeatReason.fellInWater:
        return l10n.gameDefeatWater;
      case DefeatReason.hitObstacle:
        return l10n.gameDefeatObstacle;
      case DefeatReason.outOfBounds:
        return l10n.gameDefeatOutOfBounds;
      default:
        return l10n.gameDefeatTitle;
    }
  }

  Widget _buildResultOverlay(
    BuildContext context, {
    required GameUiTheme uiTheme,
    required String title,
    required String message,
    required Color accentTop,
    required Color accentBottom,
    required Color accentBorder,
    required Color accentHighlight,
    required String emoji,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return Container(
      color: Colors.black.withValues(alpha: 0.72),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: GameBoardFrame(
            uiTheme: uiTheme,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    uiTheme.backgroundGradient[1],
                    uiTheme.backgroundGradient.last,
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 54)),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: accentHighlight,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      shadows: const [
                        Shadow(
                          color: Colors.black54,
                          offset: Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 22),
                  GameBevelButton(
                    onPressed: onPressed,
                    topColor: accentTop,
                    bottomColor: accentBottom,
                    borderLightColor: accentHighlight,
                    borderDarkColor: accentBorder,
                    glowColor: accentTop,
                    width: double.infinity,
                    height: 50,
                    borderRadius: 14,
                    child: Text(
                      buttonText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                        shadows: [
                          Shadow(
                            color: Colors.black45,
                            offset: Offset(0, 1.5),
                            blurRadius: 3,
                          ),
                        ],
                      ),
                    ),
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
