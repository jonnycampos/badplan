import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../models/level_template.dart';
import '../view_models/game_view_model.dart';
import '../l10n/app_localizations.dart';
import 'game_ui_components.dart';

class CommandPaletteWidget extends StatelessWidget {
  final GameViewModel viewModel;

  const CommandPaletteWidget({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final isPlanning = (viewModel.status == GamePlayStatus.planning);
    final hasActions = viewModel.plannedActions.isNotEmpty;
    final uiTheme = viewModel.currentTemplate.uiTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          // Fila 1: Los 6 comandos juntos (Izq, Der, Arr, Ab, Detenerse, Recoger)
          Row(
            children: [
              Expanded(
                child: _buildActionBtn(context, ActionType.moveLeft, l10n.gameActionMoveLeft, uiTheme),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildActionBtn(context, ActionType.moveRight, l10n.gameActionMoveRight, uiTheme),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildActionBtn(context, ActionType.moveUp, l10n.gameActionMoveUp, uiTheme),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildActionBtn(context, ActionType.moveDown, l10n.gameActionMoveDown, uiTheme),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildActionBtn(context, ActionType.wait, l10n.gameActionWait, uiTheme),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildActionBtn(context, ActionType.pickup, l10n.gameActionPickup, uiTheme),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Fila 2: Botón Ejecutar Plan y botón rojo Borrar
          Row(
            children: [
              // Botón Ejecutar Plan
              Expanded(
                child: GameBevelButton(
                  onPressed: isPlanning && hasActions
                      ? () => viewModel.executePlan()
                      : null,
                  topColor: uiTheme.primaryActionTop,
                  bottomColor: uiTheme.primaryActionBottom,
                  borderLightColor: Colors.white,
                  borderDarkColor: uiTheme.buttonBorderDark,
                  glowColor: uiTheme.primaryActionGlow,
                  height: 50,
                  borderRadius: 14,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.gameExecutePlan,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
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
                ),
              ),
              const SizedBox(width: 10),
              // Botón rojo 3D Borrar
              Tooltip(
                message: l10n.gameClearPlan,
                child: GameBevelButton(
                  onPressed: isPlanning && hasActions
                      ? () => viewModel.clearPlan()
                      : null,
                  topColor: const Color(0xFFEF5B5B),
                  bottomColor: const Color(0xFFB52222),
                  borderLightColor: const Color(0xFFFFBABA),
                  borderDarkColor: const Color(0xFF5A0D0D),
                  width: 56,
                  height: 50,
                  borderRadius: 14,
                  child: const Icon(
                    Icons.delete_rounded,
                    color: Colors.white,
                    size: 26,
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
        ],
      ),
    );
  }

  Widget _buildActionBtn(
    BuildContext context,
    ActionType action,
    String label,
    GameUiTheme uiTheme,
  ) {
    final isPlanning = (viewModel.status == GamePlayStatus.planning);
    final isLimitReached = (viewModel.plannedActions.length >= viewModel.maxSteps);

    return Tooltip(
      message: label,
      child: GameBevelButton(
        onPressed: isPlanning && !isLimitReached
            ? () => viewModel.addAction(action)
            : null,
        topColor: uiTheme.buttonTop,
        bottomColor: uiTheme.buttonBottom,
        borderLightColor: uiTheme.buttonBorderLight,
        borderDarkColor: uiTheme.buttonBorderDark,
        height: 48,
        borderRadius: 13,
        child: GameActionIcon(
          action: action,
          size: 25,
        ),
      ),
    );
  }
}
