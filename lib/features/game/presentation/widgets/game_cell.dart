import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/player.dart';

class GameCell extends StatelessWidget {
  final Player? player;
  final VoidCallback? onTap;
  final bool enabled;

  const GameCell({super.key, this.player, this.onTap, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: enabled && player == null ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.3),
            width: 2,
          ),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          color: colorScheme.surface,
          boxShadow: player != null
              ? [
                  BoxShadow(
                    color: _getPlayerColor(
                      player!,
                      colorScheme,
                    ).withValues(alpha: 0.3),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: player != null
              ? FittedBox(
                  child: Padding(
                    padding: const EdgeInsets.all(
                      AppConstants.cellSymbolPadding,
                    ),
                    child:
                        Text(
                              player!.symbol,
                              style: TextStyle(
                                fontFamily: AppTheme.symbolFontFamily,
                                fontSize: AppConstants.symbolFontSize,
                                color: _getPlayerColor(player!, colorScheme),
                              ),
                            )
                            .animate()
                            .scale(
                              duration: const Duration(
                                milliseconds:
                                    AppConstants.cellAnimationDuration,
                              ),
                              curve: Curves.easeOutBack,
                            )
                            .fadeIn(),
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Color _getPlayerColor(Player player, ColorScheme colorScheme) {
    return player == Player.x ? colorScheme.primary : colorScheme.secondary;
  }
}
