import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:tic_tact_toe/core/router/app_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../domain/entities/game_history_entry.dart';
import '../../domain/entities/game_result.dart';
import '../providers/game_providers.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final historyAsync = ref.watch(gameHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gameHistory),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => const HomeRoute().go(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.trash2),
            onPressed: () => _showClearDialog(context, l10n, ref),
          ),
        ],
      ),
      body: historyAsync.when(
        data: (history) => history.isEmpty
            ? Center(
                child: Text(
                  l10n.noGamesYet,
                  style: Theme.of(context).textTheme.bodyLarge,
                ).animate().fadeIn(),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: history.length,
                itemBuilder: (context, index) {
                  final entry = history[index];
                  return _buildHistoryCard(context, l10n, entry, index)
                      .animate()
                      .fadeIn(
                        delay: (index * AppConstants.listItemAnimationDelay).ms,
                      )
                      .slideX(begin: 0.1);
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            _buildErrorState(context, l10n, ref, error, stack),
      ),
    );
  }

  Widget _buildHistoryCard(
    BuildContext context,
    AppLocalizations l10n,
    GameHistoryEntry entry,
    int index,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final (resultText, resultColor) = switch (entry.result) {
      GameResultWin(:final winner) => (
        l10n.playerWins(winner.name),
        winner.id == 'x' ? colorScheme.primary : colorScheme.secondary,
      ),
      GameResultDraw() => (l10n.draw, colorScheme.tertiary),
      GameResultOngoing() => (l10n.ongoing, colorScheme.onSurface),
    };

    final duration = entry.endedAt.difference(entry.startedAt);
    final durationText = _formatDuration(duration);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.gridSizeOption(entry.boardSize),
                  style: textTheme.titleMedium,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: resultColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: resultColor),
                  ),
                  child: Text(
                    resultText,
                    style: textTheme.labelMedium?.copyWith(
                      color: resultColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  LucideIcons.mousePointerClick,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  '${l10n.moves}: ${entry.moves.length}',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(width: 16),
                Icon(
                  LucideIcons.clock,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(durationText, style: textTheme.bodyMedium),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _formatDate(entry.endedAt),
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    }
    return '${seconds}s';
  }

  String _formatDate(DateTime date) {
    final dateFormat = DateFormat.yMd().add_Hm();
    return dateFormat.format(date);
  }

  Widget _buildErrorState(
    BuildContext context,
    AppLocalizations l10n,
    WidgetRef ref,
    Object error,
    StackTrace stack,
  ) {
    debugPrint('Error loading game history: $error');
    debugPrintStack(stackTrace: stack);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              LucideIcons.triangleAlert,
              size: AppConstants.errorIconSize,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.errorLoadingHistory,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => ref.invalidate(gameHistoryProvider),
              icon: const Icon(LucideIcons.refreshCw),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearDialog(
    BuildContext context,
    AppLocalizations l10n,
    WidgetRef ref,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearHistory),
        content: Text(l10n.confirmClearHistory),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              await ref.read(clearHistoryProvider.notifier).clear();

              if (!context.mounted) return;

              Navigator.of(context).pop();
              final clearState = ref.read(clearHistoryProvider);
              if (clearState.hasError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.errorClearingHistory),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    action: SnackBarAction(
                      label: l10n.retry,
                      textColor: Colors.white,
                      onPressed: () =>
                          ref.read(clearHistoryProvider.notifier).clear(),
                    ),
                  ),
                );
              }
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
  }
}
