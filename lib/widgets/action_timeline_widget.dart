import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../view_models/game_view_model.dart';
import '../l10n/app_localizations.dart';
import 'game_ui_components.dart';

class ActionTimelineWidget extends StatelessWidget {
  final GameViewModel viewModel;

  const ActionTimelineWidget({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final actions = viewModel.plannedActions;
    final maxSteps = viewModel.maxSteps;
    final isPlanning = viewModel.status == GamePlayStatus.planning;
    final uiTheme = viewModel.currentTemplate.uiTheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ValueListenableBuilder<int>(
        valueListenable: viewModel.executingStepNotifier,
        builder: (context, executingStep, _) {
          final remaining = isPlanning
              ? (maxSteps - actions.length).clamp(0, maxSteps)
              : (actions.length - executingStep - 1).clamp(0, maxSteps);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.gameMovesRemaining(maxSteps, remaining),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                  shadows: [
                    Shadow(
                      color: Colors.black45,
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: maxSteps,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final hasAction = index < actions.length;
                    final isNextSlot = isPlanning && index == actions.length;
                    final isExecuting = !isPlanning && executingStep == index;

                    return GestureDetector(
                      onTap: hasAction && isPlanning
                          ? () => viewModel.removeActionAt(index)
                          : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9),
                          gradient: isExecuting
                              ? const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFFFFB74D), Color(0xFFEF6C00)],
                                )
                              : hasAction
                                  ? LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        uiTheme.buttonTop,
                                        uiTheme.buttonBottom,
                                      ],
                                    )
                                  : null,
                          color: hasAction || isExecuting
                              ? null
                              : isNextSlot
                                  ? Colors.white.withValues(alpha: 0.24)
                                  : Colors.white.withValues(alpha: 0.14),
                          border: Border.all(
                            color: isExecuting
                                ? Colors.white
                                : isNextSlot
                                    ? Colors.white.withValues(alpha: 0.85)
                                    : hasAction
                                        ? uiTheme.buttonBorderLight.withValues(alpha: 0.8)
                                        : Colors.white.withValues(alpha: 0.18),
                            width: isExecuting || isNextSlot ? 2 : 1.2,
                          ),
                          boxShadow: isExecuting
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFFFF9800).withValues(alpha: 0.7),
                                    blurRadius: 8,
                                  ),
                                ]
                              : isNextSlot
                                  ? [
                                      BoxShadow(
                                        color: Colors.white.withValues(alpha: 0.35),
                                        blurRadius: 6,
                                      ),
                                    ]
                                  : [],
                        ),
                        child: hasAction
                            ? Center(
                                child: GameActionIcon(
                                  action: actions[index],
                                  size: isExecuting ? 24 : 21,
                                ),
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
