import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:tic_tact_toe/core/router/app_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/game_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final currentGridSize = ref.watch(gridSizeProvider);
    final currentThemeMode = ref.watch(appThemeModeProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                      l10n.appTitle,
                      style: TextStyle(
                        fontFamily: AppTheme.symbolFontFamily,
                        fontSize: 32,
                        // letterSpacing: 8,
                        color: colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: -0.3, end: 0),
                const SizedBox(height: 48),
                _buildGridSizeSelector(
                  context,
                  l10n,
                  currentGridSize,
                  ref,
                ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2),
                const SizedBox(height: 24),
                _buildThemeModeSelector(
                  context,
                  l10n,
                  currentThemeMode,
                  ref,
                ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.2),
                const SizedBox(height: 48),
                FilledButton.icon(
                  onPressed: () {
                    ref.read(currentGameProvider.notifier).resetGame();
                    const GameRoute().go(context);
                  },
                  icon: const Icon(LucideIcons.play),
                  label: Text(l10n.newGame),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 16,
                    ),
                  ),
                ).animate().fadeIn(delay: 400.ms).scale(),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => const HistoryRoute().go(context),
                  icon: const Icon(LucideIcons.history),
                  label: Text(l10n.history),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 16,
                    ),
                  ),
                ).animate().fadeIn(delay: 500.ms).scale(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGridSizeSelector(
    BuildContext context,
    AppLocalizations l10n,
    int currentSize,
    WidgetRef ref,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.gridSize, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: AppConstants.gridSizes
              .map(
                (size) => ButtonSegment(
                  value: size,
                  label: Text(l10n.gridSizeOption(size)),
                ),
              )
              .toList(),
          selected: {currentSize},
          onSelectionChanged: (selected) {
            ref.read(gridSizeProvider.notifier).setSize(selected.first);
          },
        ),
      ],
    );
  }

  Widget _buildThemeModeSelector(
    BuildContext context,
    AppLocalizations l10n,
    ThemeMode currentMode,
    WidgetRef ref,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.theme, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<ThemeMode>(
          segments: [
            ButtonSegment(
              value: ThemeMode.system,
              label: Text(l10n.systemMode),
              icon: const Icon(LucideIcons.sunMoon),
            ),
            ButtonSegment(
              value: ThemeMode.light,
              label: Text(l10n.lightMode),
              icon: const Icon(LucideIcons.sun),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              label: Text(l10n.darkMode),
              icon: const Icon(LucideIcons.moon),
            ),
          ],
          selected: {currentMode},
          onSelectionChanged: (selected) {
            ref.read(appThemeModeProvider.notifier).setMode(selected.first);
          },
        ),
      ],
    );
  }
}
