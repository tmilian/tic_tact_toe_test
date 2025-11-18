import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:tic_tact_toe/core/router/app_router.dart';
import 'package:tic_tact_toe/features/game/domain/entities/player.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../domain/entities/game_result.dart';
import '../providers/game_providers.dart';
import '../widgets/game_board_widget.dart';
import '../widgets/game_indicator.dart';

class GamePage extends ConsumerWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final gameState = ref.watch(currentGameProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final currentPlayer = gameState.currentPlayer;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => const HomeRoute().go(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (gameState.isOngoing)
                GameIndicator(
                  message: l10n.playerTurn(currentPlayer.name),
                  color: currentPlayer == Player.x
                      ? colorScheme.primary
                      : colorScheme.secondary,
                )
              else
                _buildResultDisplay(
                  context,
                  l10n,
                  gameState.result,
                  colorScheme,
                  textTheme,
                ),
              const SizedBox(height: 24),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: GameBoardWidget(
                      board: gameState.board,
                      onCellTap: (row, col) {
                        ref
                            .read(currentGameProvider.notifier)
                            .makeMove(row, col);
                      },
                      enabled: gameState.isOngoing,
                      winningCells: switch (gameState.result) {
                        GameResultWin(:final winningCells) => winningCells,
                        _ => null,
                      },
                      winner: switch (gameState.result) {
                        GameResultWin(:final winner) => winner,
                        _ => null,
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (!gameState.isOngoing) ...[
                FilledButton.icon(
                  onPressed: () {
                    ref.read(currentGameProvider.notifier).resetGame();
                  },
                  icon: const Icon(LucideIcons.rotateCcw),
                  label: Text(l10n.playAgain),
                ).animate().fadeIn().scale(),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => const HomeRoute().go(context),
                  icon: const Icon(LucideIcons.house),
                  label: Text(l10n.backToMenu),
                ).animate().fadeIn(delay: 100.ms).scale(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultDisplay(
    BuildContext context,
    AppLocalizations l10n,
    GameResult result,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final (message, color) = switch (result) {
      GameResultWin(:final winner) => (
        l10n.playerWins(winner.name),
        winner.id == 'x' ? colorScheme.primary : colorScheme.secondary,
      ),
      GameResultDraw() => (l10n.draw, colorScheme.tertiary),
      GameResultOngoing() => ('', colorScheme.onSurface),
    };
    return GameIndicator(message: message, color: color);
  }
}
