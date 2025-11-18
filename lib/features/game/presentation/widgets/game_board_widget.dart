import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/game_board.dart';
import '../../domain/entities/player.dart';
import 'game_cell.dart';

class GameBoardWidget extends StatelessWidget {
  final GameBoard board;
  final void Function(int row, int col) onCellTap;
  final bool enabled;
  final List<(int, int)>? winningCells;
  final Player? winner;

  const GameBoardWidget({
    super.key,
    required this.board,
    required this.onCellTap,
    this.enabled = true,
    this.winningCells,
    this.winner,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.5),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.2),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: board.size,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: board.size * board.size,
                  itemBuilder: (context, index) {
                    final row = index ~/ board.size;
                    final col = index % board.size;
                    return RepaintBoundary(
                      child: GameCell(
                        player: board.cells[row][col],
                        onTap: () => onCellTap(row, col),
                        enabled: enabled,
                      ),
                    );
                  },
                ),
                if (winningCells != null && winningCells!.isNotEmpty)
                  Positioned.fill(
                    child:
                        CustomPaint(
                              painter: _WinningLinePainter(
                                winningCells: winningCells!,
                                boardSize: board.size,
                                color: _getWinnerColor(context),
                              ),
                            )
                            .animate()
                            .fadeIn(
                              duration: const Duration(
                                milliseconds:
                                    AppConstants.winLineAnimationDuration,
                              ),
                            )
                            .scale(
                              begin: const Offset(0.8, 0.8),
                              end: const Offset(1, 1),
                              duration: const Duration(
                                milliseconds: AppConstants.winLineScaleDuration,
                              ),
                              curve: Curves.elasticOut,
                            ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Color _getWinnerColor(BuildContext context) {
    if (winner == null) {
      return Theme.of(context).colorScheme.primary;
    }
    return winner!.id == 'x'
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.secondary;
  }
}

class _WinningLinePainter extends CustomPainter {
  final List<(int, int)> winningCells;
  final int boardSize;
  final Color color;

  _WinningLinePainter({
    required this.winningCells,
    required this.boardSize,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (winningCells.isEmpty) return;

    final cellWidth = size.width / boardSize;
    final cellHeight = size.height / boardSize;

    final first = winningCells.first;
    final last = winningCells.last;

    final startX = (first.$2 + 0.5) * cellWidth;
    final startY = (first.$1 + 0.5) * cellHeight;
    final endX = (last.$2 + 0.5) * cellWidth;
    final endY = (last.$1 + 0.5) * cellHeight;

    final paint = Paint()
      ..color = color
      ..strokeWidth = AppConstants.winningLineWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Draw glow effect
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..strokeWidth = AppConstants.winningLineGlowWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        AppConstants.winningLineBlurRadius,
      );

    canvas.drawLine(Offset(startX, startY), Offset(endX, endY), glowPaint);
    canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
  }

  @override
  bool shouldRepaint(covariant _WinningLinePainter oldDelegate) {
    return oldDelegate.winningCells != winningCells ||
        oldDelegate.boardSize != boardSize ||
        oldDelegate.color != color;
  }
}
